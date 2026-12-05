
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

// Available barrier categories.
const categories = [
  'Construction',
  'Sidewalks',
  'Ramps',
  'Building entrances',
  'Elevators',
  'Other',
];

// ==========================================
// BARRIER MODEL
// ==========================================
class Barrier {
  Barrier(
    this.name,
    this.category,
    this.description,
    this.location, {
    this.id,
    DateTime? created,
    this.resolved = false,
    List<String>? updates,
  })  : created = created ?? DateTime.now(),
        updates = updates ?? [];

  String? id;

  final String name;
  final String category;
  final String description;
  final LatLng location;
  final DateTime created;

  bool resolved;
  final List<String> updates;

  // Convert Firestore document into a Barrier object.
  factory Barrier.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data() ?? {};

    final timestamp = data['createdAt'];
    final status = data['status'] as String? ?? 'active';

    return Barrier(
      data['building'] as String? ?? 'Unknown location',
      data['type'] as String? ?? 'Other',
      data['description'] as String? ?? '',
      LatLng(
        (data['latitude'] as num? ?? 0).toDouble(),
        (data['longitude'] as num? ?? 0).toDouble(),
      ),
      id: doc.id,
      created: timestamp is Timestamp
          ? timestamp.toDate()
          : DateTime.now(),
      resolved: status == 'resolved',
    );
  }

  // Convert Barrier to Firestore data.
  Map<String, dynamic> toFirestore(String userId) {
    return {
      'building': name,
      'type': category,
      'description': description,
      'latitude': location.latitude,
      'longitude': location.longitude,
      'status': resolved ? 'resolved' : 'active',
      'reportedBy': userId,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}

// ==========================================
// FIREBASE BARRIER STORE
// ==========================================
class BarrierStore extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  final List<Barrier> barriers = [];

  Set<String> selected = categories.toSet();

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>?
      _barrierSubscription;

  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>?
      _updatesSubscription;

  // Updates grouped by barrier ID.
  final Map<String, List<String>> _savedUpdates = {};

  bool isLoading = true;
  bool updatesLoading = true;

  String? errorMessage;
  String? updatesErrorMessage;

  BarrierStore() {
    _listenToBarriers();
    _listenToUpdates();
  }

  // ==========================================
  // LOAD BARRIERS
  // ==========================================
  void _listenToBarriers() {
    _barrierSubscription =
        _db.collection('barriers').snapshots().listen(
      (snapshot) {
        final loaded = <Barrier>[];

        for (final doc in snapshot.docs) {
          // Recreate the model so edits to every barrier field reach listeners.
          loaded.add(Barrier.fromFirestore(doc));
        }

        loaded.sort(
          (a, b) => b.created.compareTo(a.created),
        );

        barriers
          ..clear()
          ..addAll(loaded);

        _applySavedUpdates();

        isLoading = false;
        errorMessage = null;

        notifyListeners();

        debugPrint(
          'FIRESTORE: Loaded ${barriers.length} barriers',
        );
      },
      onError: (Object error) {
        isLoading = false;
        errorMessage = error.toString();

        debugPrint('Firestore barrier error: $error');
        notifyListeners();
      },
    );
  }

  // ==========================================
  // LOAD BARRIER UPDATE HISTORY
  // ==========================================
  void _listenToUpdates() {
    _updatesSubscription =
        _db.collection('barrier_updates').snapshots().listen(
      (snapshot) {
        final grouped = <String, List<_BarrierUpdate>>{};

        for (final doc in snapshot.docs) {
          final data = doc.data();

          final barrierId = data['barrierId'];
          final updateText = data['text'];

          if (barrierId is! String ||
              updateText is! String ||
              updateText.trim().isEmpty) {
            continue;
          }

          final timestamp = data['updatedAt'];

          final updateDate = timestamp is Timestamp
              ? timestamp.toDate()
              : DateTime.now();

          grouped.putIfAbsent(barrierId, () => []);

          grouped[barrierId]!.add(
            _BarrierUpdate(
              text: updateText,
              date: updateDate,
            ),
          );
        }

        _savedUpdates.clear();

        for (final entry in grouped.entries) {
          final entries = entry.value;

          entries.sort(
            (a, b) => b.date.compareTo(a.date),
          );

          _savedUpdates[entry.key] = entries.map((update) {
            return '${update.date.toLocal()}: ${update.text}';
          }).toList();
        }

        _applySavedUpdates();

        updatesLoading = false;
        updatesErrorMessage = null;

        notifyListeners();

        debugPrint(
          'FIRESTORE: Loaded ${snapshot.docs.length} updates',
        );
      },
      onError: (Object error) {
        updatesLoading = false;
        updatesErrorMessage = error.toString();

        debugPrint('Firestore updates error: $error');
        notifyListeners();
      },
    );
  }

  // Attach saved updates to their barriers.
  void _applySavedUpdates() {
    for (final barrier in barriers) {
      if (barrier.id == null) continue;

      final saved = _savedUpdates[barrier.id!] ?? [];

      barrier.updates
        ..clear()
        ..addAll(saved);
    }
  }

  // ==========================================
  // FILTERING
  // ==========================================
  List<Barrier> get visible {
    return barriers
        .where(
          (barrier) =>
              !barrier.resolved &&
              selected.contains(barrier.category),
        )
        .toList();
  }

  void filter(Set<String> values) {
    selected = {...values};
    notifyListeners();
  }

  // ==========================================
  // ADD NEW BARRIER
  // ==========================================
  Future<void> add(Barrier barrier) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw StateError('User is not authenticated.');
    }

    try {
      // Read from the server before accepting a new report. A cached profile
      // could miss a restriction applied by a moderator on another device.
      final profile = await _db.collection('users').doc(user.uid).get(
            const GetOptions(source: Source.server),
          );
      if (!profile.exists) {
        throw StateError('Your user profile could not be found.');
      }
      if (profile.data()?['isRestricted'] == true) {
        throw StateError('Reporting is disabled for this account.');
      }

      final document = await _db
          .collection('barriers')
          .add(barrier.toFirestore(user.uid));

      barrier.id = document.id;

      debugPrint(
        'FIRESTORE: Barrier saved ${document.id}',
      );
    } catch (error) {
      debugPrint('Error saving barrier: $error');
      rethrow;
    }
  }

  // ==========================================
  // RESOLVE BARRIER + SAVE HISTORY
  // ==========================================
  Future<void> resolve(Barrier barrier) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw StateError('User is not authenticated.');
    }

    final id = barrier.id;

    if (id == null) {
      throw StateError('Barrier has no Firestore ID.');
    }

    if (barrier.resolved) {
      throw StateError('Barrier is already resolved.');
    }

    final barrierRef = _db.collection('barriers').doc(id);

    final updateRef = _db
        .collection('barrier_updates')
        .doc('resolution_$id');

    // Update status and save history atomically.
    final batch = _db.batch();

    batch.update(barrierRef, {
      'status': 'resolved',
    });

    batch.set(updateRef, {
      'barrierId': id,
      'userId': user.uid,
      'oldStatus': 'active',
      'newStatus': 'resolved',
      'text': 'Barrier marked as resolved',
      'updatedAt': FieldValue.serverTimestamp(),
    });

    await batch.commit();

    debugPrint(
      'FIRESTORE: Barrier resolved and history saved: $id',
    );
  }

  // ==========================================
  // SUBMIT BARRIER TEXT UPDATE
  // ==========================================
  Future<void> update(Barrier barrier, String text) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw StateError('User is not authenticated.');
    }

    if (barrier.id == null) {
      throw StateError('Barrier has no Firestore ID.');
    }

    final cleanedText = text.trim();

    if (cleanedText.isEmpty) {
      throw ArgumentError('Update cannot be empty.');
    }

    if (cleanedText.length > 2000) {
      throw ArgumentError(
        'Update cannot exceed 2000 characters.',
      );
    }

    if (barrier.resolved) {
      throw StateError(
        'Cannot update a resolved barrier.',
      );
    }

    try {
      await _db.collection('barrier_updates').add({
        'barrierId': barrier.id,
        'userId': user.uid,
        'oldStatus': 'active',
        'newStatus': 'active',
        'text': cleanedText,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      debugPrint(
        'FIRESTORE: Update saved for ${barrier.id}',
      );
    } catch (error) {
      debugPrint('Error saving update: $error');
      rethrow;
    }
  }

  // ==========================================
  // CLEANUP
  // ==========================================
  @override
  void dispose() {
    _barrierSubscription?.cancel();
    _updatesSubscription?.cancel();

    super.dispose();
  }
}

// Helper class for sorting updates.
class _BarrierUpdate {
  final String text;
  final DateTime date;

  _BarrierUpdate({
    required this.text,
    required this.date,
  });
}
