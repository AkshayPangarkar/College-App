import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Add new student when they sign up
  Future<void> addStudent(String uid, String name, String email, String rollNo) async {
    await _firestore.collection("students").doc(uid).set({
      "name": name,
      "email": email,
      "rollNo": rollNo,
      "createdAt": FieldValue.serverTimestamp(),
    });
  }

  // Get all students for admin panel
  Stream<QuerySnapshot> getStudents() {
    return _firestore.collection("students").orderBy("rollNo").snapshots();
  }

  // Add marks for a student
  Future<void> addMarks(String studentId, Map<String, dynamic> marks) async {
    await _firestore
        .collection("students")
        .doc(studentId)
        .collection("marks")
        .add(marks);
  }

  // Get marks for one student (for student view)
  Stream<QuerySnapshot> getMarks(String studentId) {
    return _firestore
        .collection("students")
        .doc(studentId)
        .collection("marks")
        .snapshots();
  }
}
