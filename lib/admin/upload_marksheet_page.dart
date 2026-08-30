import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class UploadMarksheet extends StatelessWidget {
  const UploadMarksheet({super.key});

  @override
  Widget build(BuildContext context) {
    final CollectionReference studentsCollection =
        FirebaseFirestore.instance.collection("students_list");

    return Scaffold(
      appBar: AppBar(
        title: const Text("Upload Marks"),
        backgroundColor: Colors.deepPurple,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: studentsCollection.orderBy('createdAt', descending: false).snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final students = snapshot.data!.docs;

          if (students.isEmpty) {
            return const Center(child: Text("No students registered yet."));
          }

          return ListView.builder(
            itemCount: students.length,
            itemBuilder: (context, index) {
              final student = students[index].data() as Map<String, dynamic>;
              final studentId = students[index].id;

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: ListTile(
                  title: Text(student['name'] ?? "Unknown Name",
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(
                      "Roll No: ${student['roll_no']}  |  Email: ${student['email']}"),
                  trailing: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple,
                    ),
                    onPressed: () =>
                        _showMarksDialog(context, studentId, student['name']),
                    child: const Text("Add Marks",style: TextStyle(color: Colors.white),),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  // 📄 Popup for entering 4 subject marks
  void _showMarksDialog(BuildContext context, String studentId, String name) {
    final sub1 = TextEditingController();
    final sub2 = TextEditingController();
    final sub3 = TextEditingController();
    final sub4 = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Enter Marks for $name"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildMarkField("Subject 1", sub1),
            _buildMarkField("Subject 2", sub2),
            _buildMarkField("Subject 3", sub3),
            _buildMarkField("Subject 4", sub4),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              if (sub1.text.isEmpty ||
                  sub2.text.isEmpty ||
                  sub3.text.isEmpty ||
                  sub4.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Please enter all marks")),
                );
                return;
              }

              await FirebaseFirestore.instance
                  .collection("students_list")
                  .doc(studentId)
                  .collection("marks")
                  .add({
                "subject1": sub1.text,
                "subject2": sub2.text,
                "subject3": sub3.text,
                "subject4": sub4.text,
                "timestamp": FieldValue.serverTimestamp(),
              });

              Navigator.pop(context);

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text("Marks added for $name")),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple),
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  // 📘 Helper method for input fields
  Widget _buildMarkField(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }
}

// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';

// class UploadMarksheet extends StatelessWidget {
//   const UploadMarksheet({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final studentsStream = FirebaseFirestore.instance
//         .collection('students_list')
//         .orderBy('createdAt', descending: true)
//         .snapshots();

//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Upload Marksheet"),
//         backgroundColor: Colors.deepPurple,
//       ),
//       backgroundColor: const Color(0xFFF8EFFF),
//       body: StreamBuilder<QuerySnapshot>(
//         stream: studentsStream,
//         builder: (context, snapshot) {
//           if (snapshot.connectionState == ConnectionState.waiting) {
//             return const Center(child: CircularProgressIndicator());
//           }

//           if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
//             return const Center(child: Text("No registered students found"));
//           }

//           final students = snapshot.data!.docs;

//           return ListView.builder(
//             itemCount: students.length,
//             itemBuilder: (context, index) {
//               final student = students[index].data() as Map<String, dynamic>;
//               final studentId = students[index].id;

//               return Card(
//                 margin:
//                     const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//                 elevation: 4,
//                 shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(15)),
//                 child: ListTile(
//                   leading: const Icon(Icons.person, color: Colors.deepPurple),
//                   title: Text(student['name'] ?? "Unnamed"),
//                   subtitle: Text("Roll No: ${student['roll_no'] ?? 'N/A'}"),
//                   trailing: ElevatedButton(
//                     onPressed: () =>
//                         _showMarksDialog(context, studentId, student['name']),
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Colors.deepPurple,
//                     ),
//                     child: const Text("Add Marks"),
//                   ),
//                 ),
//               );
//             },
//           );
//         },
//       ),
//     );
//   }

//   void _showMarksDialog(
//       BuildContext context, String studentId, String studentName) {
//     final sub1 = TextEditingController();
//     final sub2 = TextEditingController();
//     final sub3 = TextEditingController();
//     final sub4 = TextEditingController();

//     showDialog(
//       context: context,
//       builder: (_) => AlertDialog(
//         title: Text("Enter Marks for $studentName"),
//         content: SingleChildScrollView(
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               _markField("Subject 1", sub1),
//               _markField("Subject 2", sub2),
//               _markField("Subject 3", sub3),
//               _markField("Subject 4", sub4),
//             ],
//           ),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text("Cancel"),
//           ),
//           ElevatedButton(
//             onPressed: () async {
//               await FirebaseFirestore.instance
//                   .collection('students_list')
//                   .doc(studentId)
//                   .collection('marks')
//                   .add({
//                 'subject1': sub1.text.trim(),
//                 'subject2': sub2.text.trim(),
//                 'subject3': sub3.text.trim(),
//                 'subject4': sub4.text.trim(),
//                 'timestamp': FieldValue.serverTimestamp(),
//               });

//               Navigator.pop(context);
//               ScaffoldMessenger.of(context).showSnackBar(
//                 const SnackBar(content: Text("Marks added successfully!")),
//               );
//             },
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Colors.deepPurple,
//             ),
//             child: const Text("Save"),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _markField(String label, TextEditingController controller) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 6),
//       child: TextField(
//         controller: controller,
//         keyboardType: TextInputType.number,
//         decoration: InputDecoration(
//           labelText: label,
//           border: const OutlineInputBorder(),
//         ),
//       ),
//     );
//   }
// }

// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebasepractice/firestore_service.dart';

// class UploadMarksheet extends StatelessWidget {
//   const UploadMarksheet({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final firestoreService = FirestoreService();

//     return Scaffold(
//       appBar: AppBar(title: const Text("Upload Marks"), backgroundColor: Colors.deepPurple),
//       body: StreamBuilder<QuerySnapshot>(
//         stream: firestoreService.getStudents(),
//         builder: (context, snapshot) {
//           if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
//           final students = snapshot.data!.docs;

//           return ListView.builder(
//             itemCount: students.length,
//             itemBuilder: (context, index) {
//               final data = students[index].data() as Map<String, dynamic>;
//               final studentId = students[index].id;

//               return Card(
//                 margin: const EdgeInsets.all(10),
//                 child: ListTile(
//                   title: Text(data['name'] ?? 'Unknown'),
//                   subtitle: Text("Roll No: ${data['rollNo']}  |  ${data['email']}"),
//                   trailing: ElevatedButton(
//                     child: const Text("Add Marks"),
//                     onPressed: () => _showMarksDialog(context, studentId),
//                   ),
//                 ),
//               );
//             },
//           );
//         },
//       ),
//     );
//   }

//   void _showMarksDialog(BuildContext context, String studentId) {
//     final sub1 = TextEditingController();
//     final sub2 = TextEditingController();
//     final sub3 = TextEditingController();
//     final sub4 = TextEditingController();

//     showDialog(
//       context: context,
//       builder: (_) => AlertDialog(
//         title: const Text("Enter Marks (out of 100)"),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             _markField("Subject 1", sub1),
//             _markField("Subject 2", sub2),
//             _markField("Subject 3", sub3),
//             _markField("Subject 4", sub4),
//           ],
//         ),
//         actions: [
//           TextButton(
//             onPressed: () async {
//               await FirestoreService().addMarks(studentId, {
//                 "subject1": sub1.text,
//                 "subject2": sub2.text,
//                 "subject3": sub3.text,
//                 "subject4": sub4.text,
//                 "timestamp": FieldValue.serverTimestamp(),
//               });
//               Navigator.pop(context);
//             },
//             child: const Text("Save"),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _markField(String label, TextEditingController controller) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 5),
//       child: TextField(
//         controller: controller,
//         keyboardType: TextInputType.number,
//         decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
//       ),
//     );
//   }
// }

// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';

// class UploadMarksheet extends StatelessWidget {
//   const UploadMarksheet({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Upload Marksheet"),
//         backgroundColor: Colors.deepPurple,
//       ),
//       body: StreamBuilder<QuerySnapshot>(
//         stream: FirebaseFirestore.instance
//             .collection('students')
//             .orderBy('email')
//             .snapshots(),
//         builder: (context, snapshot) {
//           if (snapshot.connectionState == ConnectionState.waiting) {
//             return const Center(child: CircularProgressIndicator());
//           }

//           if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
//             return const Center(child: Text("No registered students found."));
//           }

//           final students = snapshot.data!.docs;

//           return ListView.builder(
//             itemCount: students.length,
//             itemBuilder: (context, index) {
//               final data = students[index].data() as Map<String, dynamic>;
//               return Card(
//                 margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//                 child: ListTile(
//                   title: Text(data['email'] ?? 'No Name'),
//                   trailing: ElevatedButton(
//                     onPressed: () {
//                       // open marks entry form
//                     },
//                     child: const Text("Add Marks"),
//                   ),
//                 ),
//               );
//             },
//           );
//         },
//       ),
//     );
//   }
// }
// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';

// class UploadMarksheetPage extends StatelessWidget {
//   const UploadMarksheetPage({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Upload Marksheet"),
//         backgroundColor: Colors.deepPurple,
//       ),
//       backgroundColor: const Color(0xFFF8EFFF),
//       body: StreamBuilder<QuerySnapshot>(
//         stream: FirebaseFirestore.instance
//             .collection('students')
//             .orderBy('roll_no')
//             .snapshots(),
//         builder: (context, snapshot) {
//           if (snapshot.connectionState == ConnectionState.waiting) {
//             return const Center(child: CircularProgressIndicator());
//           }

//           if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
//             return const Center(
//               child: Text("No registered students found."),
//             );
//           }

//           final students = snapshot.data!.docs;

//           return ListView.builder(
//             padding: const EdgeInsets.all(10),
//             itemCount: students.length,
//             itemBuilder: (context, index) {
//               final data = students[index].data() as Map<String, dynamic>;
//               final docId = students[index].id;

//               return Card(
//                 margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
//                 child: ListTile(
//                   title: Text(
//                     data['name'] ?? 'Unnamed Student',
//                     style: const TextStyle(
//                       fontWeight: FontWeight.bold,
//                       fontSize: 18,
//                     ),
//                   ),
//                   subtitle: Text(
//                     "Email: ${data['email'] ?? ''}\nRoll No: ${data['roll_no'] ?? '-'}",
//                     style: const TextStyle(fontSize: 14),
//                   ),
//                   trailing: ElevatedButton(
//                     onPressed: () {
//                       _openMarksDialog(context, docId, data['name']);
//                     },
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Colors.deepPurple,
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(20),
//                       ),
//                     ),
//                     child: const Text("Add Marks"),
//                   ),
//                 ),
//               );
//             },
//           );
//         },
//       ),
//     );
//   }

//   void _openMarksDialog(BuildContext context, String docId, String studentName) {
//     final TextEditingController sub1 = TextEditingController();
//     final TextEditingController sub2 = TextEditingController();
//     final TextEditingController sub3 = TextEditingController();
//     final TextEditingController sub4 = TextEditingController();

//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: Text("Enter Marks for $studentName"),
//         content: SingleChildScrollView(
//           child: Column(
//             children: [
//               _marksField("Subject 1", sub1),
//               _marksField("Subject 2", sub2),
//               _marksField("Subject 3", sub3),
//               _marksField("Subject 4", sub4),
//             ],
//           ),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text("Cancel"),
//           ),
//           ElevatedButton(
//             onPressed: () async {
//               try {
//                 int s1 = int.tryParse(sub1.text) ?? 0;
//                 int s2 = int.tryParse(sub2.text) ?? 0;
//                 int s3 = int.tryParse(sub3.text) ?? 0;
//                 int s4 = int.tryParse(sub4.text) ?? 0;

//                 int total = s1 + s2 + s3 + s4;
//                 double percentage = total / 4;
//                 String grade;

//                 if (percentage >= 90) {
//                   grade = "A+";
//                 } else if (percentage >= 80) {
//                   grade = "A";
//                 } else if (percentage >= 70) {
//                   grade = "B";
//                 } else if (percentage >= 60) {
//                   grade = "C";
//                 } else {
//                   grade = "D";
//                 }

//                 await FirebaseFirestore.instance
//                     .collection('students')
//                     .doc(docId)
//                     .update({
//                   'marks': {
//                     'subject1': s1,
//                     'subject2': s2,
//                     'subject3': s3,
//                     'subject4': s4,
//                     'total': total,
//                     'percentage': percentage,
//                     'grade': grade,
//                   },
//                 });

//                 Navigator.pop(context);
//                 ScaffoldMessenger.of(context).showSnackBar(
//                   const SnackBar(content: Text("Marks uploaded successfully")),
//                 );
//               } catch (e) {
//                 ScaffoldMessenger.of(context).showSnackBar(
//                   SnackBar(content: Text("Error: $e")),
//                 );
//               }
//             },
//             child: const Text("Save"),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _marksField(String label, TextEditingController controller) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 6),
//       child: TextField(
//         controller: controller,
//         keyboardType: TextInputType.number,
//         decoration: InputDecoration(
//           labelText: label,
//           border: const OutlineInputBorder(),
//         ),
//       ),
//     );
//   }
// }
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';

// class UploadMarksheetPage extends StatelessWidget {
//   const UploadMarksheetPage({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Upload Marksheet"),
//         backgroundColor: Colors.deepPurple,
//       ),
//       backgroundColor: const Color(0xFFF8EFFF),
//       body: StreamBuilder<QuerySnapshot>(
//         stream: FirebaseFirestore.instance.collection('Curd').snapshots(),
//         builder: (context, snapshot) {
//           if (snapshot.connectionState == ConnectionState.waiting) {
//             return const Center(child: CircularProgressIndicator());
//           }

//           if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
//             return const Center(child: Text("No registered students found."));
//           }

//           final students = snapshot.data!.docs;

//           return ListView.builder(
//             itemCount: students.length,
//             itemBuilder: (context, index) {
//               final data = students[index].data() as Map<String, dynamic>;
//               final studentId = students[index].id;
//               final name = data['NameAttribute'] ?? 'Unknown';
//               final address = data['AddressAttribute'] ?? 'N/A';

//               return Card(
//                 margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//                 child: ListTile(
//                   title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
//                   subtitle: Text("Address: $address"),
//                   trailing: ElevatedButton(
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Colors.deepPurple,
//                     ),
//                     onPressed: () {
//                       _showAddMarksDialog(context, studentId, name);
//                     },
//                     child: const Text("Add Marks"),
//                   ),
//                 ),
//               );
//             },
//           );
//         },
//       ),
//     );
//   }

//   // ------------------------------------------
//   // 🔹 Function to show dialog and save marks
//   // ------------------------------------------
//   void _showAddMarksDialog(BuildContext context, String studentId, String name) {
//     final TextEditingController sub1 = TextEditingController();
//     final TextEditingController sub2 = TextEditingController();
//     final TextEditingController sub3 = TextEditingController();
//     final TextEditingController sub4 = TextEditingController();

//     showDialog(
//       context: context,
//       builder: (context) {
//         return AlertDialog(
//           title: Text("Add Marks for $name"),
//           content: SingleChildScrollView(
//             child: Column(
//               children: [
//                 _marksField(sub1, "Subject 1 Marks"),
//                 _marksField(sub2, "Subject 2 Marks"),
//                 _marksField(sub3, "Subject 3 Marks"),
//                 _marksField(sub4, "Subject 4 Marks"),
//               ],
//             ),
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.pop(context),
//               child: const Text("Cancel"),
//             ),
//             ElevatedButton(
//               style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple),
//               onPressed: () async {
//                 final s1 = int.tryParse(sub1.text) ?? 0;
//                 final s2 = int.tryParse(sub2.text) ?? 0;
//                 final s3 = int.tryParse(sub3.text) ?? 0;
//                 final s4 = int.tryParse(sub4.text) ?? 0;

//                 final total = s1 + s2 + s3 + s4;
//                 final percentage = total / 4;
//                 final grade = _getGrade(percentage);

//                 await FirebaseFirestore.instance
//                     .collection('Curd')
//                     .doc(studentId)
//                     .update({
//                   'marks': {
//                     'subject1': s1,
//                     'subject2': s2,
//                     'subject3': s3,
//                     'subject4': s4,
//                     'total': total,
//                     'percentage': percentage,
//                     'grade': grade,
//                   },
//                 });

//                 Navigator.pop(context);
//                 ScaffoldMessenger.of(context).showSnackBar(
//                   SnackBar(content: Text("Marks added for $name")),
//                 );
//               },
//               child: const Text("Save"),
//             ),
//           ],
//         );
//       },
//     );
//   }

//   // ------------------------------------------
//   // 🔹 Helper Widget for Marks Input
//   // ------------------------------------------
//   Widget _marksField(TextEditingController controller, String label) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 6),
//       child: TextField(
//         controller: controller,
//         keyboardType: TextInputType.number,
//         decoration: InputDecoration(
//           labelText: label,
//           border: const OutlineInputBorder(),
//         ),
//       ),
//     );
//   }

//   // ------------------------------------------
//   // 🔹 Grade Calculator
//   // ------------------------------------------
//   String _getGrade(double percentage) {
//     if (percentage >= 90) return "A+";
//     if (percentage >= 80) return "A";
//     if (percentage >= 70) return "B";
//     if (percentage >= 60) return "C";
//     if (percentage >= 50) return "D";
//     return "F";
//   }
// }
// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';

// class UploadMarksheetPage extends StatefulWidget {
//   const UploadMarksheetPage({super.key});

//   @override
//   State<UploadMarksheetPage> createState() => _UploadMarksheetPageState();
// }

// class _UploadMarksheetPageState extends State<UploadMarksheetPage> {
//   final FirebaseFirestore _firestore = FirebaseFirestore.instance;

//   // Marks controllers for subjects
//   final Map<String, TextEditingController> _controllers = {
//     'Math': TextEditingController(),
//     'Physics': TextEditingController(),
//     'Chemistry': TextEditingController(),
//     'English': TextEditingController(),
//   };

//   Future<void> _saveMarks(String studentId, String name, int rollNo) async {
//     final marks = {
//       'Math': int.parse(_controllers['Math']!.text),
//       'Physics': int.parse(_controllers['Physics']!.text),
//       'Chemistry': int.parse(_controllers['Chemistry']!.text),
//       'English': int.parse(_controllers['English']!.text),
//     };

//     final total = marks.values.reduce((a, b) => a + b);
//     final percentage = total / marks.length;
//     final grade = percentage >= 90
//         ? 'A+'
//         : percentage >= 80
//             ? 'A'
//             : percentage >= 70
//                 ? 'B'
//                 : percentage >= 60
//                     ? 'C'
//                     : 'D';

//     await _firestore.collection('marksheets').doc(studentId).set({
//       'name': name,
//       'roll_no': rollNo,
//       'marks': marks,
//       'total': total,
//       'percentage': percentage,
//       'grade': grade,
//       'updated_at': DateTime.now(),
//     });

//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(content: Text("Marks uploaded for Roll No. $rollNo")),
//     );

//     // Clear fields for next student
//     _controllers.forEach((key, controller) => controller.clear());
//   }

//   void _showMarksDialog(String studentId, String name, int rollNo) {
//     showDialog(
//       context: context,
//       builder: (_) => AlertDialog(
//         title: Text("Enter Marks - $name (Roll $rollNo)"),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: _controllers.entries.map((entry) {
//             return Padding(
//               padding: const EdgeInsets.symmetric(vertical: 5),
//               child: TextField(
//                 controller: entry.value,
//                 keyboardType: TextInputType.number,
//                 decoration: InputDecoration(
//                   labelText: entry.key,
//                   border: const OutlineInputBorder(),
//                 ),
//               ),
//             );
//           }).toList(),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text("Cancel"),
//           ),
//           ElevatedButton(
//             onPressed: () {
//               _saveMarks(studentId, name, rollNo);
//               Navigator.pop(context);
//             },
//             child: const Text("Save"),
//           ),
//         ],
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Upload Marksheet"),
//         backgroundColor: Colors.deepPurple,
//       ),
//       body: StreamBuilder<QuerySnapshot>(
//         stream: _firestore
//             .collection('students')
//             .orderBy('roll_no', descending: false)
//             .limit(20)
//             .snapshots(),
//         builder: (context, snapshot) {
//           if (!snapshot.hasData) {
//             return const Center(child: CircularProgressIndicator());
//           }

//           final students = snapshot.data!.docs;

//           return ListView.builder(
//             itemCount: students.length,
//             itemBuilder: (context, index) {
//               final data = students[index].data() as Map<String, dynamic>;
//               final name = data['name'] ?? 'Unknown';
//               final rollNo = data['roll_no'] ?? index + 1;

//               return Card(
//                 margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
//                 child: ListTile(
//                   title: Text("Roll No: $rollNo"),
//                   subtitle: Text(name),
//                   trailing: ElevatedButton(
//                     onPressed: () {
//                       _showMarksDialog(students[index].id, name, rollNo);
//                     },
//                     child: const Text("Add Marks"),
//                   ),
//                 ),
//               );
//             },
//           );
//         },
//       ),
//     );
//   }
// }
