import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CurdTuotrial {
  final CollectionReference studentsCollection =
      FirebaseFirestore.instance.collection("students_list");

  Future<void> Create(String name, String rollNo, String email) async {
    // ✅ Check if student already registered (same email)
    final existing = await studentsCollection
        .where('email', isEqualTo: email)
        .get();

    if (existing.docs.isNotEmpty) {
      throw Exception("This student is already registered!");
    }

    // ✅ Save new student
    await studentsCollection.add({
      "name": name,
      "roll_no": rollNo,
      "email": email,
      "createdAt": FieldValue.serverTimestamp(),
    });
  }
}


// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebasepractice/Create.dart';

// class CurdTuotrial {
//   final CollectionReference obj=FirebaseFirestore.instance.collection("Curd");
//   Future <void> Create(
//     String Name,
//     String Age,
//     String Address,
//   ){
//     return obj.add({
//       "NameAttribute":Name,
//       "AgeAttribute":Age,
//       "AddressAttribute":Address,
//     });
//   }
// }