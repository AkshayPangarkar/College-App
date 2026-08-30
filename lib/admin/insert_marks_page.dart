import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class InsertMarksPage extends StatefulWidget {
  final String studentId;
  final String studentName;
  final int rollNo;

  const InsertMarksPage({
    super.key,
    required this.studentId,
    required this.studentName,
    required this.rollNo,
  });

  @override
  State<InsertMarksPage> createState() => _InsertMarksPageState();
}

class _InsertMarksPageState extends State<InsertMarksPage> {
  final _formKey = GlobalKey<FormState>();
  final Map<String, TextEditingController> _controllers = {
    'Math': TextEditingController(),
    'Physics': TextEditingController(),
    'Chemistry': TextEditingController(),
    'English': TextEditingController(),
  };

  Future<void> _saveMarks() async {
    if (_formKey.currentState!.validate()) {
      final marks = {
        'Math': int.parse(_controllers['Math']!.text),
        'Physics': int.parse(_controllers['Physics']!.text),
        'Chemistry': int.parse(_controllers['Chemistry']!.text),
        'English': int.parse(_controllers['English']!.text),
      };

      final total = marks.values.reduce((a, b) => a + b);
      final percentage = total / marks.length;
      final grade = percentage >= 90
          ? 'A+'
          : percentage >= 80
              ? 'A'
              : percentage >= 70
                  ? 'B'
                  : percentage >= 60
                      ? 'C'
                      : 'D';

      await FirebaseFirestore.instance
          .collection('marksheets')
          .doc(widget.studentId)
          .set({
        'roll_no': widget.rollNo,
        'name': widget.studentName,
        'marks': marks,
        'total': total,
        'percentage': percentage,
        'grade': grade,
        'uploadedAt': DateTime.now(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Marks saved successfully")),
      );

      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Insert Marks: ${widget.studentName}")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              ..._controllers.entries.map((entry) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: TextFormField(
                      controller: entry.value,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: entry.key,
                        border: const OutlineInputBorder(),
                      ),
                      validator: (val) {
                        if (val == null || val.isEmpty) return "Enter marks";
                        final num = int.tryParse(val);
                        if (num == null || num < 0 || num > 100) {
                          return "Enter valid marks (0–100)";
                        }
                        return null;
                      },
                    ),
                  )),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: _saveMarks,
                icon: const Icon(Icons.save),
                label: const Text("Save Marks",style: TextStyle(color: Colors.white),),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
