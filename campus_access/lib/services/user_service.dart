
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UserService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> createUserIfNeeded() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw StateError('User is not authenticated.');
    }

    final userRef = _db.collection('users').doc(user.uid);

    final existing = await userRef.get();

    if (existing.exists) {
      return;
    }

    try {
      await userRef.set({
        'createdAt': FieldValue.serverTimestamp(),
        'reportCount': 0,
        'isRestricted': false,
      });
    } on FirebaseException {
      // A second session may have created the same profile.
      // Check whether it exists before treating this as a failure.
      final latest = await userRef.get();

      if (!latest.exists) {
        rethrow;
      }
    }
  }
}
