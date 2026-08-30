import 'package:flutter/material.dart';

class AcademicMaterialPage extends StatelessWidget {
  const AcademicMaterialPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Academic Material")),
      body: const Center(
        child: Text(
          "This is the Academic Material upload page",
          style: TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}
