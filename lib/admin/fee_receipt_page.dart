import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FeeReceiptPage extends StatelessWidget {
  const FeeReceiptPage({super.key});

  @override
  Widget build(BuildContext context) {
    final studentsStream =
        FirebaseFirestore.instance.collection("students_list").snapshots();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Add Fee Receipt"),
        backgroundColor: Colors.deepPurple,
      ),
      backgroundColor: const Color(0xFFF8EFFF),
      body: StreamBuilder<QuerySnapshot>(
        stream: studentsStream,
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          if (snapshot.data!.docs.isEmpty) return const Center(child: Text("No students registered."));

          final students = snapshot.data!.docs;

          return ListView.builder(
            itemCount: students.length,
            itemBuilder: (context, index) {
              final student = students[index];
              final data = student.data() as Map<String, dynamic>;
              return Card(
                margin: const EdgeInsets.all(10),
                child: ListTile(
                  title: Text(data["name"] ?? "Unknown"),
                  subtitle: Text("Roll No: ${data["roll_no"]}"),
                  trailing: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple),
                    onPressed: () => _showReceiptDialog(context, student.id),
                    child: const Text("Add Receipt",style: TextStyle(color: Colors.white),),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _showReceiptDialog(BuildContext context, String studentId) {
    final amountController = TextEditingController();
    final modeController = TextEditingController();
    final txnController = TextEditingController();
    final dateController = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Enter Fee Receipt Details"),
        content: SingleChildScrollView(
          child: Column(
            children: [
              _field("Amount (₹)", amountController),
              _field("Payment Mode", modeController),
              _field("Transaction ID", txnController),
              _field("Date (YYYY-MM-DD)", dateController),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await FirebaseFirestore.instance
                  .collection("students_list")
                  .doc(studentId)
                  .collection("fee_receipt")
                  .add({
                "amount": amountController.text,
                "payment_mode": modeController.text,
                "transaction_id": txnController.text,
                "date": dateController.text,
                "timestamp": FieldValue.serverTimestamp(),
              });
              Navigator.pop(context);
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  Widget _field(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }
}

// import 'package:flutter/material.dart';

// class FeeReceiptPage extends StatelessWidget {
//   const FeeReceiptPage({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text("Fee Receipt")),
//       body: const Center(
//         child: Text(
//           "This is the Fee Receipt upload page",
//           style: TextStyle(fontSize: 18),
//         ),
//       ),
//     );
//   }
// }
