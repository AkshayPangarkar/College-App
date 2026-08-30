import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class StudentMarksheet extends StatelessWidget {
  const StudentMarksheet({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser!;
    final email = user.email ?? "unknown";

    // 🔹 Get student document based on email
    final studentQuery = FirebaseFirestore.instance
        .collection("students_list")
        .where("email", isEqualTo: email)
        .snapshots();

    return Scaffold(
      appBar: AppBar(
        title: const Text("My Marksheet"),
        backgroundColor: Colors.deepPurple,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: studentQuery,
        builder: (context, studentSnapshot) {
          if (!studentSnapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          if (studentSnapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text("You are not registered yet."),
            );
          }

          final studentDoc = studentSnapshot.data!.docs.first;
          final studentId = studentDoc.id;

          // 🔹 Fetch marks from student's subcollection
          final marksStream = FirebaseFirestore.instance
              .collection("students_list")
              .doc(studentId)
              .collection("marks")
              .orderBy("timestamp", descending: true)
              .snapshots();

          return StreamBuilder<QuerySnapshot>(
            stream: marksStream,
            builder: (context, marksSnapshot) {
              if (!marksSnapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              if (marksSnapshot.data!.docs.isEmpty) {
                return const Center(
                  child: Text("No marks uploaded yet."),
                );
              }

              final marks =
                  marksSnapshot.data!.docs.first.data() as Map<String, dynamic>;

              // 🔹 Convert marks safely to int
              int s1 = int.tryParse(marks['subject1'] ?? '0') ?? 0;
              int s2 = int.tryParse(marks['subject2'] ?? '0') ?? 0;
              int s3 = int.tryParse(marks['subject3'] ?? '0') ?? 0;
              int s4 = int.tryParse(marks['subject4'] ?? '0') ?? 0;

              int total = s1 + s2 + s3 + s4;
              double avg = total / 4;

              String grade = avg >= 90
                  ? "A+"
                  : avg >= 75
                      ? "A"
                      : avg >= 60
                          ? "B"
                          : avg >= 40
                              ? "C"
                              : "F";

              return Padding(
                padding: const EdgeInsets.all(20),
                child: Card(
                  elevation: 5,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Center(
                          child: Text(
                            "Student Marksheet",
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.deepPurple,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Divider(color: Colors.grey[400]),
                        Text("Name: ${studentDoc['name']}"),
                        Text("Email: ${studentDoc['email']}"),
                        Text("Roll No: ${studentDoc['roll_no']}"),
                        const SizedBox(height: 15),
                        const Text(
                          "Marks:",
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 10),
                        Text("Subject 1: $s1"),
                        Text("Subject 2: $s2"),
                        Text("Subject 3: $s3"),
                        Text("Subject 4: $s4"),
                        const SizedBox(height: 10),
                        Divider(color: Colors.grey[400]),
                        Text("Total Marks: $total / 400"),
                        Text("Average: ${avg.toStringAsFixed(2)}%"),
                        Text(
                          "Grade: $grade",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: grade == "F" ? Colors.red : Colors.green,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// import 'package:flutter/material.dart';
// import 'package:firebasepractice/curd_tuotrial.dart';
// import 'package:firebase_auth/firebase_auth.dart';

// class Create extends StatefulWidget {
//   const Create({super.key});

//   @override
//   State<Create> createState() => _CreateState();
// }

// class _CreateState extends State<Create> {
//   final TextEditingController nameController = TextEditingController();
//   final TextEditingController rollController = TextEditingController();

//   @override
//   void dispose() {
//     nameController.dispose();
//     rollController.dispose();
//     super.dispose();
//   }

//   Future<void> submitData() async {
//     String name = nameController.text.trim();
//     String rollno = rollController.text.trim();

//     if (name.isEmpty || rollno.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Please fill all fields")),
//       );
//       return;
//     }

//     try {
//       final user = FirebaseAuth.instance.currentUser;
//       final email = user?.email ?? "unknown";

//       await CurdTuotrial().Create(name, rollno, email);

//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Student added successfully!")),
//       );

//       nameController.clear();
//       rollController.clear();
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("Error: $e")),
//       );
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Add Student"),
//         backgroundColor: Colors.deepPurple,
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(20),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             TextFormField(
//               controller: nameController,
//               decoration: InputDecoration(
//                 labelText: "Name",
//                 border: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(20),
//                 ),
//               ),
//             ),
//             const SizedBox(height: 20),
//             TextFormField(
//               controller: rollController,
//               keyboardType: TextInputType.number,
//               decoration: InputDecoration(
//                 labelText: "Roll No.",
//                 border: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(20),
//                 ),
//               ),
//             ),
//             const SizedBox(height: 30),
//             ElevatedButton(
//               onPressed: submitData,
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: Colors.deepPurple,
//                 padding: const EdgeInsets.symmetric(horizontal: 100, vertical: 14),
//               ),
//               child: const Text(
//                 "Submit",
//                 style: TextStyle(color: Colors.white),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
