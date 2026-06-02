import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class HabitService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Stream<DocumentSnapshot> getUserHabits() {
    final uid = _auth.currentUser!.uid;
    return _firestore.collection('habits').doc(uid).snapshots();
  }

  Future<void> toggleHabit(String habitId, bool currentValue) async {
    final uid = _auth.currentUser!.uid;
    await _firestore.collection('habits').doc(uid).set({
      habitId: !currentValue
    }, SetOptions(merge: true));
  }
}