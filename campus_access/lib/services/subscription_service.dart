
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SubscriptionService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get userId {
    final user = _auth.currentUser;

    if (user == null) {
      throw StateError('User is not authenticated.');
    }

    return user.uid;
  }

  String _subscriptionId(String barrierId) {
    return '${userId}_$barrierId';
  }

  DocumentReference<Map<String, dynamic>> _subscriptionRef(
    String barrierId,
  ) {
    return _db
        .collection('barrier_subscriptions')
        .doc(_subscriptionId(barrierId));
  }

  // Check subscription status in real time.
  Stream<bool> isSubscribed(String barrierId) {
    return _subscriptionRef(barrierId)
        .snapshots()
        .map((snapshot) {
      if (!snapshot.exists) return false;
      return snapshot.data()?['isActive'] == true;
    });
  }

  // Follow a barrier.
  Future<void> subscribe(String barrierId) async {
    final barrierRef = _db.collection('barriers').doc(barrierId);

    final barrier = await barrierRef.get();

    if (!barrier.exists) {
      throw StateError('Barrier no longer exists.');
    }

    if (barrier.data()?['status'] != 'active') {
      throw StateError('Only active barriers can be followed.');
    }

    final ref = _subscriptionRef(barrierId);
    final existing = await ref.get();

    if (existing.exists) {
      if (existing.data()?['isActive'] == true) return;

      await ref.update({
        'isActive': true,
        // Start a new follow period so updates posted while unfollowed
        // are excluded from My Updates.
        'createdAt': FieldValue.serverTimestamp(),
        'lastSeenAt': FieldValue.serverTimestamp(),
      });
    } else {
      await ref.set({
        'barrierId': barrierId,
        'userId': userId,
        'createdAt': FieldValue.serverTimestamp(),
        'isActive': true,
      });
    }
  }

  // Stop following a barrier.
  Future<void> unsubscribe(String barrierId) async {
    final ref = _subscriptionRef(barrierId);
    final existing = await ref.get();

    if (existing.exists) {
      await ref.update({
        'isActive': false,
      });
    }
  }

  // Get all subscriptions belonging to the current user.
  Stream<List<String>> getMySubscriptions() {
    return _db
        .collection('barrier_subscriptions')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .where((doc) => doc.data()['isActive'] == true)
          .map((doc) => doc.data()['barrierId'] as String)
          .toList();
    });
  }
}
