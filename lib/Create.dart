import 'package:flutter/material.dart';
import 'package:firebasepractice/curd_tuotrial.dart';
import 'package:firebase_auth/firebase_auth.dart';

class Create extends StatefulWidget {
  const Create({super.key});

  @override
  State<Create> createState() => _CreateState();
}

class _CreateState extends State<Create> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController rollController = TextEditingController();

  @override
  void dispose() {
    nameController.dispose();
    rollController.dispose();
    super.dispose();
  }

  Future<void> submitData() async {
    String name = nameController.text.trim();
    String rollno = rollController.text.trim();

    if (name.isEmpty || rollno.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all fields")),
      );
      return;
    }

    try {
      // 🔹 Get logged-in user email
      final user = FirebaseAuth.instance.currentUser;
      final email = user?.email ?? "unknown";

      // 🔹 Call Firestore create method
      await CurdTuotrial().Create(name, rollno, email);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Student added successfully!")),
      );

      nameController.clear();
      rollController.clear();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Add Student"),
        backgroundColor: Colors.deepPurple,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextFormField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: "Name",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: rollController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: "Roll No.",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: submitData,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                padding:
                    const EdgeInsets.symmetric(horizontal: 100, vertical: 14),
              ),
              child: const Text(
                "Submit",
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// import 'package:flutter/material.dart';
// import 'package:firebasepractice/curd_tuotrial.dart';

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

//   void submitData() async {
//     String name = nameController.text.trim();
//     String rollno = rollController.text.trim();

//     if (name.isEmpty || rollno.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Please fill all fields")),
//       );
//       return;
//     }

//     await CurdTuotrial().Create(name, rollno);

//     ScaffoldMessenger.of(context).showSnackBar(
//       const SnackBar(content: Text("Student added successfully!")),
//     );

//     nameController.clear();
//     rollController.clear();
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
//                 padding:
//                     const EdgeInsets.symmetric(horizontal: 100, vertical: 14),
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

// import 'package:flutter/material.dart';
// import 'package:firebasepractice/curd_tuotrial.dart';

// class Create extends StatefulWidget {
//   const Create({super.key});

//   @override
//   State<Create> createState() => _CreateState();
// }

// class _CreateState extends State<Create> {
//   // 🔹 Add TextEditingControllers
//   final TextEditingController nameController = TextEditingController();
//   final TextEditingController rollController = TextEditingController();
//   // final TextEditingController emailaddressController = TextEditingController();

//   // 🔹 Dispose them to avoid memory leaks
//   @override
//   void dispose() {
//     nameController.dispose();
//     rollController.dispose();
//     // emailaddressController.dispose();
//     super.dispose();
//   }

//   // 🔹 Function to submit data to Firestore
//   void submitData() async {
//     String name = nameController.text.trim();
//     String rollno = rollController.text.trim();
//     // String address = emailaddressController.text.trim();

//     if (name.isEmpty || rollno.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Please fill all fields")),
//       );
//       return;
//     }

//     await CurdTuotrial().Create(name, rollno);

//     ScaffoldMessenger.of(context).showSnackBar(
//       const SnackBar(content: Text("Data added successfully!")),
//     );

//     // Clear fields after successful submission
//     nameController.clear();
//     rollController.clear();
//     // emailaddressController.clear();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Padding(
//         padding: const EdgeInsets.all(20),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             TextFormField(
//               controller: nameController,
//               decoration: InputDecoration(
//                 label: const Text("Name"),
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
//                 label: const Text("roll no."),
//                 border: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(20),
//                 ),
//               ),
//             ),
//             // const SizedBox(height: 20),
//             // TextFormField(
//             //   controller: emailaddressController,
//             //   decoration: InputDecoration(
//             //     label: const Text("Address"),
//             //     border: OutlineInputBorder(
//             //       borderRadius: BorderRadius.circular(20),
//             //     ),
//             //   ),
//             // ),
//             const SizedBox(height: 30),
//             ElevatedButton(
//               onPressed: submitData,
//               child: const Text("Submit"),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
