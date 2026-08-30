import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class StudentFeeReceipt extends StatelessWidget {
  const StudentFeeReceipt({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser!;
    final email = user.email ?? "unknown";

    final studentQuery = FirebaseFirestore.instance
        .collection("students_list")
        .where("email", isEqualTo: email)
        .snapshots();

    return Scaffold(
      appBar: AppBar(
        title: const Text("My Fee Receipt"),
        backgroundColor: Colors.deepPurple,
      ),
      backgroundColor: const Color(0xFFF8EFFF),
      body: StreamBuilder<QuerySnapshot>(
        stream: studentQuery,
        builder: (context, studentSnapshot) {
          if (!studentSnapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          if (studentSnapshot.data!.docs.isEmpty) {
            return const Center(child: Text("You are not registered yet."));
          }

          final studentDoc = studentSnapshot.data!.docs.first;
          final studentId = studentDoc.id;

          final feeReceiptStream = FirebaseFirestore.instance
              .collection("students_list")
              .doc(studentId)
              .collection("fee_receipt")
              .orderBy("timestamp", descending: true)
              .snapshots();

          return StreamBuilder<QuerySnapshot>(
            stream: feeReceiptStream,
            builder: (context, receiptSnapshot) {
              if (!receiptSnapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              if (receiptSnapshot.data!.docs.isEmpty) {
                return const Center(child: Text("No Fee Receipt found."));
              }

              final receipt =
                  receiptSnapshot.data!.docs.first.data() as Map<String, dynamic>;

              return Padding(
                padding: const EdgeInsets.all(20),
                child: Card(
                  elevation: 6,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Center(
                          child: Text(
                            "COLLEGE FEE RECEIPT",
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const Divider(),
                        Text("Name: ${studentDoc['name']}"),
                        Text("Roll No: ${studentDoc['roll_no']}"),
                        Text("Email: ${studentDoc['email']}"),
                        const SizedBox(height: 20),
                        Text("Amount Paid: ₹${receipt['amount']}"),
                        Text("Payment Mode: ${receipt['payment_mode']}"),
                        Text("Transaction ID: ${receipt['transaction_id']}"),
                        Text("Date: ${receipt['date']}"),
                        const SizedBox(height: 20),
                        const Divider(),
                        const Center(
                          child: Text(
                            "Thank you for your payment!",
                            style: TextStyle(
                                fontWeight: FontWeight.bold, color: Colors.green),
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
