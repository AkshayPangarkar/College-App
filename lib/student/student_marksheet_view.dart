import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class StudentMarksheet extends StatelessWidget {
  const StudentMarksheet({super.key});

  @override
  Widget build(BuildContext context) {
    final userEmail = FirebaseAuth.instance.currentUser!.email;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Marksheet'),
        backgroundColor: const Color(0xFF534AB7),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      backgroundColor: const Color(0xFFF4F2FF),
      body: FutureBuilder<QuerySnapshot>(
        future: FirebaseFirestore.instance
            .collection('students_list')
            .where('email', isEqualTo: userEmail)
            .get(),
        builder: (context, studentSnap) {
          if (studentSnap.connectionState == ConnectionState.waiting) {
            return const Center(
                child: CircularProgressIndicator(color: Color(0xFF534AB7)));
          }
          if (!studentSnap.hasData || studentSnap.data!.docs.isEmpty) {
            return const Center(child: Text('Student record not found.'));
          }

          final studentDoc = studentSnap.data!.docs.first;
          final studentId = studentDoc.id;

          return StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('students_list')
                .doc(studentId)
                .collection('marks')
                .orderBy('timestamp', descending: true)
                .snapshots(),
            builder: (context, marksSnap) {
              if (marksSnap.connectionState == ConnectionState.waiting) {
                return const Center(
                    child: CircularProgressIndicator(color: Color(0xFF534AB7)));
              }
              if (!marksSnap.hasData || marksSnap.data!.docs.isEmpty) {
                return const Center(child: Text('No marks uploaded yet.'));
              }

              final m = marksSnap.data!.docs.first.data() as Map<String, dynamic>;
              final s1 = int.tryParse(m['subject1'] ?? '0') ?? 0;
              final s2 = int.tryParse(m['subject2'] ?? '0') ?? 0;
              final s3 = int.tryParse(m['subject3'] ?? '0') ?? 0;
              final s4 = int.tryParse(m['subject4'] ?? '0') ?? 0;
              final total = s1 + s2 + s3 + s4;
              final avg = total / 4;
              final grade = avg >= 90 ? 'A+' : avg >= 75 ? 'A' : avg >= 60 ? 'B' : avg >= 40 ? 'C' : 'F';
              final name = studentDoc['name'] ?? 'N/A';
              final rollNo = studentDoc['roll_no'] ?? 'N/A';
              final subjects = {'Subject 1': s1, 'Subject 2': s2, 'Subject 3': s3, 'Subject 4': s4};

              return SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: Colors.deepPurple.shade100),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  clipBehavior: Clip.hardEdge,
                  child: Column(
                    children: [
                      // ── College header ─────────────────────────────
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
                        decoration: BoxDecoration(
                          border: Border(bottom: BorderSide(color: Colors.deepPurple.shade100)),
                        ),
                        child: Column(
                          children: [
                            Container(
                              width: 50, height: 50,
                              decoration: BoxDecoration(
                                color: const Color(0xFFEEEDFE),
                                shape: BoxShape.circle,
                                border: Border.all(color: const Color(0xFFAFA9EC)),
                              ),
                              child: const Center(
                                child: Text('VIIT',
                                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF3C3489))),
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Vishwakarma Institute of Information Technology, Pune',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Department of Electronics & Telecommunication Engineering',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                            ),
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.deepPurple.shade200),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                'STATEMENT OF MARKS',
                                style: TextStyle(
                                    fontSize: 11, letterSpacing: 1.5,
                                    color: Colors.deepPurple.shade400, fontWeight: FontWeight.w500),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // ── Student info grid ──────────────────────────
                      _infoGrid([
                        ['Student name', name],
                        ['Roll no.', rollNo],
                        ['Email', userEmail ?? 'N/A'],
                        ['Semester / Year', 'Semester V  ·  2024–25'],
                      ]),

                      // ── Marks table ───────────────────────────────
                      _marksTable(subjects, total),

                      // ── Summary row ───────────────────────────────
                      _summaryRow(total, avg, grade),

                      // ── Download footer ───────────────────────────
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          border: Border(top: BorderSide(color: Colors.deepPurple.shade50)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Computer-generated document · No signature required',
                              style: TextStyle(fontSize: 10, color: Colors.grey.shade400),
                            ),
                            ElevatedButton.icon(
                              onPressed: () => _downloadPdf(
                                context: context,
                                name: name, rollNo: rollNo, email: userEmail ?? '',
                                subjects: subjects, total: total, avg: avg, grade: grade,
                              ),
                              icon: const Icon(Icons.download, size: 14),
                              label: const Text('Download PDF', style: TextStyle(fontSize: 12)),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFEEEDFE),
                                foregroundColor: const Color(0xFF3C3489),
                                elevation: 0,
                                side: const BorderSide(color: Color(0xFFAFA9EC)),
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  static Widget _infoGrid(List<List<String>> cells) {
    return Container(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.deepPurple.shade50)),
      ),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2, childAspectRatio: 4.5,
        ),
        itemCount: cells.length,
        itemBuilder: (_, i) {
          final isOdd = i % 2 == 0;
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              border: Border(
                right: isOdd ? BorderSide(color: Colors.deepPurple.shade50) : BorderSide.none,
                bottom: BorderSide(color: Colors.deepPurple.shade50),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(cells[i][0], style: const TextStyle(fontSize: 10, color: Colors.grey)),
                const SizedBox(height: 2),
                Text(cells[i][1], style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                    overflow: TextOverflow.ellipsis),
              ],
            ),
          );
        },
      ),
    );
  }

  static Widget _marksTable(Map<String, int> subjects, int total) {
    final headers = ['#', 'Subject', 'Max marks', 'Marks obtained', 'Status'];
    final colWidths = [30.0, null, 90.0, 110.0, 80.0];

    return Table(
      columnWidths: {
        0: const FixedColumnWidth(30),
        1: const FlexColumnWidth(),
        2: const FixedColumnWidth(90),
        3: const FixedColumnWidth(110),
        4: const FixedColumnWidth(80),
      },
      border: TableBorder(
        bottom: BorderSide(color: Colors.deepPurple.shade50),
        horizontalInside: BorderSide(color: Colors.deepPurple.shade50),
      ),
      children: [
        // Header row
        TableRow(
          decoration: const BoxDecoration(color: Color(0xFFEEEDFE)),
          children: headers.map((h) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
            child: Text(h,
                style: const TextStyle(
                    fontSize: 10, fontWeight: FontWeight.w500,
                    color: Color(0xFF3C3489), letterSpacing: 0.3),
                textAlign: (h == 'Max marks' || h == 'Marks obtained' || h == 'Status')
                    ? TextAlign.center : TextAlign.left),
          )).toList(),
        ),
        // Subject rows
        ...subjects.entries.toList().asMap().entries.map((e) {
          final idx = e.key + 1;
          final entry = e.value;
          final passed = entry.value >= 40;
          return TableRow(children: [
            _cell('$idx', color: Colors.grey.shade400, center: false),
            _cell(entry.key, center: false),
            _cell('100'),
            _cell('${entry.value}', bold: true),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 10),
              child: Center(child: _statusBadge(passed)),
            ),
          ]);
        }),
        // Total row
        TableRow(
          decoration: BoxDecoration(color: Colors.deepPurple.shade50),
          children: [
            _cell('', center: false),
            _cell('Total', bold: true, center: false),
            _cell('${subjects.length * 100}', bold: true),
            _cell('$total', bold: true),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 10),
              child: Center(child: _statusBadge(total >= subjects.length * 40)),
            ),
          ],
        ),
      ],
    );
  }

  static Widget _cell(String text, {bool bold = false, bool center = true, Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 10),
      child: Text(text,
          textAlign: center ? TextAlign.center : TextAlign.left,
          style: TextStyle(
              fontSize: 12, fontWeight: bold ? FontWeight.w600 : FontWeight.normal,
              color: color)),
    );
  }

  static Widget _statusBadge(bool passed) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(
        color: passed ? const Color(0xFFEAF3DE) : const Color(0xFFFCEBEB),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        passed ? 'Pass' : 'Fail',
        style: TextStyle(
            fontSize: 11, fontWeight: FontWeight.w500,
            color: passed ? const Color(0xFF3B6D11) : const Color(0xFFA32D2D)),
      ),
    );
  }

  static Widget _summaryRow(int total, double avg, String grade) {
    return Container(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.deepPurple.shade50)),
      ),
      child: Row(
        children: [
          _summaryCell('Total marks', '$total / ${4 * 100}'),
          _summaryDivider(),
          _summaryCell('Percentage', '${avg.toStringAsFixed(2)}%'),
          _summaryDivider(),
          _summaryCell('Grade', grade),
        ],
      ),
    );
  }

  static Widget _summaryCell(String label, String value) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
        child: Column(children: [
          Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
          const SizedBox(height: 4),
          Text(value,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: Color(0xFF3C3489))),
        ]),
      ),
    );
  }

  static Widget _summaryDivider() => Container(
      width: 0.5, height: 40, color: Colors.deepPurple.shade100);

  // ── PDF generation ──────────────────────────────────────────────────
  static Future<void> _downloadPdf({
    required BuildContext context,
    required String name, required String rollNo, required String email,
    required Map<String, int> subjects,
    required int total, required double avg, required String grade,
  }) async {
    final pdf = pw.Document();

    pdf.addPage(pw.Page(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(36),
      build: (ctx) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          // Header
          pw.Container(
            padding: const pw.EdgeInsets.all(16),
            decoration: pw.BoxDecoration(
              color: PdfColor.fromHex('534AB7'),
              borderRadius: pw.BorderRadius.circular(10),
            ),
            child: pw.Column(children: [
              pw.Text('Vishwakarma Institute of Information Technology, Pune',
                  textAlign: pw.TextAlign.center,
                  style: pw.TextStyle(color: PdfColors.white, fontSize: 14, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 4),
              pw.Text('Dept. of Electronics & Telecommunication Engineering',
                  textAlign: pw.TextAlign.center,
                  style: pw.TextStyle(color: PdfColor.fromHex('AFA9EC'), fontSize: 10)),
              pw.SizedBox(height: 8),
              pw.Text('STATEMENT OF MARKS',
                  textAlign: pw.TextAlign.center,
                  style: pw.TextStyle(color: PdfColor.fromHex('CECBF6'),
                      fontSize: 11, letterSpacing: 1.5, fontWeight: pw.FontWeight.bold)),
            ]),
          ),
          pw.SizedBox(height: 16),

          // Student info table
          pw.Table(
            border: pw.TableBorder.all(color: PdfColor.fromHex('EEEDFE'), width: 0.5),
            children: [
              pw.TableRow(children: [
                _pdfInfoCell('Student name', name),
                _pdfInfoCell('Roll no.', rollNo),
              ]),
              pw.TableRow(children: [
                _pdfInfoCell('Email', email),
                _pdfInfoCell('Semester / Year', 'Semester V  ·  2024–25'),
              ]),
            ],
          ),
          pw.SizedBox(height: 16),

          // Marks table
          pw.Table(
            border: pw.TableBorder.all(color: PdfColor.fromHex('EEEDFE'), width: 0.5),
            columnWidths: {
              0: const pw.FixedColumnWidth(24),
              1: const pw.FlexColumnWidth(),
              2: const pw.FixedColumnWidth(70),
              3: const pw.FixedColumnWidth(90),
              4: const pw.FixedColumnWidth(50),
            },
            children: [
              // Header
              pw.TableRow(
                decoration: pw.BoxDecoration(color: PdfColor.fromHex('EEEDFE')),
                children: ['#', 'Subject', 'Max marks', 'Marks obtained', 'Status']
                    .map((h) => pw.Padding(
                  padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  child: pw.Text(h,
                      style: pw.TextStyle(
                          fontSize: 9, fontWeight: pw.FontWeight.bold,
                          color: PdfColor.fromHex('3C3489'))),
                ))
                    .toList(),
              ),
              // Rows
              ...subjects.entries.toList().asMap().entries.map((e) {
                final idx = e.key + 1;
                final entry = e.value;
                return pw.TableRow(children: [
                  _pdfCell('$idx', color: PdfColor.fromHex('888780')),
                  _pdfCell(entry.key),
                  _pdfCell('100', align: pw.TextAlign.center),
                  _pdfCell('${entry.value}', bold: true, align: pw.TextAlign.center),
                  pw.Padding(
                    padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    child: pw.Container(
                      padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: pw.BoxDecoration(
                        color: entry.value >= 40 ? PdfColor.fromHex('EAF3DE') : PdfColor.fromHex('FCEBEB'),
                        borderRadius: pw.BorderRadius.circular(10),
                      ),
                      child: pw.Text(
                        entry.value >= 40 ? 'Pass' : 'Fail',
                        textAlign: pw.TextAlign.center,
                        style: pw.TextStyle(
                            fontSize: 9,
                            color: entry.value >= 40 ? PdfColor.fromHex('3B6D11') : PdfColor.fromHex('A32D2D')),
                      ),
                    ),
                  ),
                ]);
              }),
              // Total
              pw.TableRow(
                decoration: pw.BoxDecoration(color: PdfColor.fromHex('F0EFFE')),
                children: [
                  _pdfCell(''),
                  _pdfCell('Total', bold: true),
                  _pdfCell('${subjects.length * 100}', bold: true, align: pw.TextAlign.center),
                  _pdfCell('$total', bold: true, align: pw.TextAlign.center),
                  pw.Padding(
                    padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    child: pw.Container(
                      padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: pw.BoxDecoration(
                        color: PdfColor.fromHex('EAF3DE'),
                        borderRadius: pw.BorderRadius.circular(10),
                      ),
                      child: pw.Text('Pass',
                          textAlign: pw.TextAlign.center,
                          style: pw.TextStyle(fontSize: 9, color: PdfColor.fromHex('3B6D11'))),
                    ),
                  ),
                ],
              ),
            ],
          ),
          pw.SizedBox(height: 16),

          // Summary
          pw.Container(
            padding: const pw.EdgeInsets.all(14),
            decoration: pw.BoxDecoration(
              color: PdfColor.fromHex('EEEDFE'),
              borderRadius: pw.BorderRadius.circular(8),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
              children: [
                _pdfSummaryCell('Total marks', '$total / ${subjects.length * 100}'),
                _pdfSummaryCell('Percentage', '${avg.toStringAsFixed(2)}%'),
                _pdfSummaryCell('Grade', grade),
                _pdfSummaryCell('Result', avg >= 40 ? 'PASS' : 'FAIL'),
              ],
            ),
          ),

          pw.Spacer(),
          pw.Divider(color: PdfColor.fromHex('EEEDFE')),
          pw.Text(
            'This is a computer-generated document and does not require a physical signature.',
            style: pw.TextStyle(fontSize: 8, color: PdfColor.fromHex('888780')),
          ),
        ],
      ),
    ));

    await Printing.layoutPdf(
      onLayout: (_) async => pdf.save(),
      name: 'marksheet_$rollNo.pdf',
    );
  }

  static pw.Widget _pdfInfoCell(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
        pw.Text(label, style: pw.TextStyle(fontSize: 8, color: PdfColor.fromHex('888780'))),
        pw.SizedBox(height: 2),
        pw.Text(value, style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold)),
      ]),
    );
  }

  static pw.Widget _pdfCell(String text, {bool bold = false, pw.TextAlign align = pw.TextAlign.left, PdfColor? color}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 7),
      child: pw.Text(text,
          textAlign: align,
          style: pw.TextStyle(fontSize: 10, fontWeight: bold ? pw.FontWeight.bold : null, color: color)),
    );
  }

  static pw.Widget _pdfSummaryCell(String label, String value) {
    return pw.Column(children: [
      pw.Text(label, style: pw.TextStyle(fontSize: 8, color: PdfColor.fromHex('534AB7'))),
      pw.SizedBox(height: 4),
      pw.Text(value, style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: PdfColor.fromHex('3C3489'))),
    ]);
  }
}
  // import 'package:flutter/material.dart';
  // import 'package:cloud_firestore/cloud_firestore.dart';
  // import 'package:firebase_auth/firebase_auth.dart';
  //
  // class StudentMarksheet extends StatelessWidget {
  //   const StudentMarksheet({super.key});
  //
  //   @override
  //   Widget build(BuildContext context) {
  //     final user = FirebaseAuth.instance.currentUser!;
  //     final userEmail = user.email;
  //
  //     return Scaffold(
  //       appBar: AppBar(
  //         title: const Text("My Marksheet"),
  //         backgroundColor: Colors.deepPurple,
  //       ),
  //       backgroundColor: const Color(0xFFF8EFFF),
  //       body: FutureBuilder<QuerySnapshot>(
  //         // 🔹 Find the student by email from 'students_list'
  //         future: FirebaseFirestore.instance
  //             .collection('students_list')
  //             .where('email', isEqualTo: userEmail)
  //             .get(),
  //         builder: (context, studentSnapshot) {
  //           if (studentSnapshot.connectionState == ConnectionState.waiting) {
  //             return const Center(child: CircularProgressIndicator());
  //           }
  //
  //           if (!studentSnapshot.hasData || studentSnapshot.data!.docs.isEmpty) {
  //             return const Center(child: Text("Student record not found."));
  //           }
  //
  //           final studentDoc = studentSnapshot.data!.docs.first;
  //           final studentId = studentDoc.id;
  //
  //           // 🔹 Listen to marks under this student's document
  //           final marksStream = FirebaseFirestore.instance
  //               .collection('students_list')
  //               .doc(studentId)
  //               .collection('marks')
  //               .orderBy('timestamp', descending: true)
  //               .snapshots();
  //
  //           return StreamBuilder<QuerySnapshot>(
  //             stream: marksStream,
  //             builder: (context, marksSnapshot) {
  //               if (marksSnapshot.connectionState == ConnectionState.waiting) {
  //                 return const Center(child: CircularProgressIndicator());
  //               }
  //
  //               if (!marksSnapshot.hasData || marksSnapshot.data!.docs.isEmpty) {
  //                 return const Center(child: Text("No marks uploaded yet."));
  //               }
  //
  //               final marks =
  //                   marksSnapshot.data!.docs.first.data() as Map<String, dynamic>;
  //
  //               int s1 = int.tryParse(marks['subject1'] ?? '0') ?? 0;
  //               int s2 = int.tryParse(marks['subject2'] ?? '0') ?? 0;
  //               int s3 = int.tryParse(marks['subject3'] ?? '0') ?? 0;
  //               int s4 = int.tryParse(marks['subject4'] ?? '0') ?? 0;
  //
  //               int total = s1 + s2 + s3 + s4;
  //               double avg = total / 4;
  //               String grade = avg >= 90
  //                   ? "A+"
  //                   : avg >= 75
  //                       ? "A"
  //                       : avg >= 60
  //                           ? "B"
  //                           : avg >= 40
  //                               ? "C"
  //                               : "F";
  //
  //               return Padding(
  //                 padding: const EdgeInsets.all(20),
  //                 child: Card(
  //                   elevation: 6,
  //                   shape: RoundedRectangleBorder(
  //                     borderRadius: BorderRadius.circular(16),
  //                   ),
  //                   child: Padding(
  //                     padding: const EdgeInsets.all(16),
  //                     child: Column(
  //                       crossAxisAlignment: CrossAxisAlignment.start,
  //                       children: [
  //                         const Center(
  //                           child: Text(
  //                             "COLLEGE MARKSHEET",
  //                             style: TextStyle(
  //                                 fontSize: 22, fontWeight: FontWeight.bold),
  //                           ),
  //                         ),
  //                         const Divider(thickness: 1.5),
  //                         const SizedBox(height: 10),
  //                         Text("Name: ${studentDoc['name'] ?? 'N/A'}"),
  //                         Text("Roll No: ${studentDoc['roll_no'] ?? 'N/A'}"),
  //                         Text("Email: $userEmail"),
  //                         const SizedBox(height: 20),
  //                         const Divider(),
  //                         _row("Subject 1", s1),
  //                         _row("Subject 2", s2),
  //                         _row("Subject 3", s3),
  //                         _row("Subject 4", s4),
  //                         const Divider(),
  //                         _row("Total Marks", total),
  //                         _row("Average (%)", avg.toStringAsFixed(2)),
  //                         _row("Grade", grade, bold: true),
  //                       ],
  //                     ),
  //                   ),
  //                 ),
  //               );
  //             },
  //           );
  //         },
  //       ),
  //     );
  //   }
  //
  //   Widget _row(String label, dynamic value, {bool bold = false}) {
  //     return Padding(
  //       padding: const EdgeInsets.symmetric(vertical: 6),
  //       child: Row(
  //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //         children: [
  //           Text(label,
  //               style:
  //                   const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
  //           Text(
  //             value.toString(),
  //             style: TextStyle(
  //               fontSize: 16,
  //               fontWeight: bold ? FontWeight.bold : FontWeight.normal,
  //             ),
  //           ),
  //         ],
  //       ),
  //     );
  //   }
  // }

// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';

// class StudentMarksheet extends StatelessWidget {
//   const StudentMarksheet({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final user = FirebaseAuth.instance.currentUser!;
//     final marksStream = FirebaseFirestore.instance
//         .collection("students")
//         .doc(user.uid)
//         .collection("marks")
//         .snapshots();

//     return Scaffold(
//       appBar: AppBar(title: const Text("My Marksheet")),
//       body: StreamBuilder<QuerySnapshot>(
//         stream: marksStream,
//         builder: (context, snapshot) {
//           if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
//           if (snapshot.data!.docs.isEmpty) return const Center(child: Text("No marks uploaded yet"));

//           final marks = snapshot.data!.docs.last.data() as Map<String, dynamic>;

//           int s1 = int.tryParse(marks['subject1'] ?? '0') ?? 0;
//           int s2 = int.tryParse(marks['subject2'] ?? '0') ?? 0;
//           int s3 = int.tryParse(marks['subject3'] ?? '0') ?? 0;
//           int s4 = int.tryParse(marks['subject4'] ?? '0') ?? 0;

//           int total = s1 + s2 + s3 + s4;
//           double avg = total / 4;

//           String grade = avg >= 90
//               ? "A+"
//               : avg >= 75
//                   ? "A"
//                   : avg >= 60
//                       ? "B"
//                       : avg >= 40
//                           ? "C"
//                           : "F";

//           return Padding(
//             padding: const EdgeInsets.all(20),
//             child: Card(
//               elevation: 5,
//               child: Padding(
//                 padding: const EdgeInsets.all(16),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     const Text("Marksheet", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
//                     const Divider(),
//                     Text("Subject 1: $s1"),
//                     Text("Subject 2: $s2"),
//                     Text("Subject 3: $s3"),
//                     Text("Subject 4: $s4"),
//                     const SizedBox(height: 10),
//                     Text("Total: $total"),
//                     Text("Average: ${avg.toStringAsFixed(2)}%"),
//                     Text("Grade: $grade", style: const TextStyle(fontWeight: FontWeight.bold)),
//                   ],
//                 ),
//               ),
//             ),
//           );
//         },
//       ),
//     );
//   }
// }

// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';
// import 'package:firebase_auth/firebase_auth.dart';

// class StudentMarksheet extends StatelessWidget {
//   const StudentMarksheet({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final user = FirebaseAuth.instance.currentUser!;
//     final marksStream = FirebaseFirestore.instance
//         .collection("students")
//         .doc(user.uid)
//         .collection("marks")
//         .snapshots();

//     return Scaffold(
//       appBar: AppBar(title: const Text("My Marksheet")),
//       body: StreamBuilder<QuerySnapshot>(
//         stream: marksStream,
//         builder: (context, snapshot) {
//           if (snapshot.connectionState == ConnectionState.waiting) {
//             return const Center(child: CircularProgressIndicator());
//           }

//           if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
//             return const Center(child: Text("No marks available yet."));
//           }

//           final marks = snapshot.data!.docs.first.data() as Map<String, dynamic>;

//           return Padding(
//             padding: const EdgeInsets.all(16.0),
//             child: Card(
//               elevation: 5,
//               child: Padding(
//                 padding: const EdgeInsets.all(20.0),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text("Subject 1: ${marks['subject1']}", style: const TextStyle(fontSize: 18)),
//                     Text("Subject 2: ${marks['subject2']}", style: const TextStyle(fontSize: 18)),
//                     Text("Subject 3: ${marks['subject3']}", style: const TextStyle(fontSize: 18)),
//                     Text("Subject 4: ${marks['subject4']}", style: const TextStyle(fontSize: 18)),
//                   ],
//                 ),
//               ),
//             ),
//           );
//         },
//       ),
//     );
//   }
// }

// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';

// class StudentMarksheetView extends StatelessWidget {
//   const StudentMarksheetView({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final user = FirebaseAuth.instance.currentUser;

//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("My Marksheet"),
//         backgroundColor: Colors.deepPurple,
//       ),
//       body: FutureBuilder<DocumentSnapshot>(
//         future: FirebaseFirestore.instance
//             .collection('marksheets')
//             .doc(user!.uid)
//             .get(),
//         builder: (context, snapshot) {
//           if (snapshot.connectionState == ConnectionState.waiting) {
//             return const Center(child: CircularProgressIndicator());
//           }

//           if (!snapshot.hasData || !snapshot.data!.exists) {
//             return const Center(
//                 child: Text("No marks found. Contact admin."));
//           }

//           final data = snapshot.data!.data() as Map<String, dynamic>;
//           final marks = Map<String, dynamic>.from(data['marks']);

//           return Padding(
//             padding: const EdgeInsets.all(16),
//             child: Card(
//               elevation: 6,
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(15),
//               ),
//               child: Padding(
//                 padding: const EdgeInsets.all(20),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.center,
//                   children: [
//                     const Text(
//                       "COLLEGE OF ENGINEERING",
//                       style: TextStyle(
//                           fontSize: 20,
//                           fontWeight: FontWeight.bold,
//                           letterSpacing: 1.2),
//                     ),
//                     const SizedBox(height: 10),
//                     Text("Name: ${data['name']}"),
//                     Text("Roll No: ${data['roll_no']}"),
//                     const Divider(thickness: 2),
//                     const SizedBox(height: 10),
//                     ...marks.entries.map((e) => Row(
//                           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                           children: [
//                             Text(e.key),
//                             Text("${e.value}/100"),
//                           ],
//                         )),
//                     const Divider(thickness: 2),
//                     const SizedBox(height: 10),
//                     Text("Total: ${data['total']}"),
//                     Text("Percentage: ${data['percentage'].toStringAsFixed(2)}%"),
//                     Text("Grade: ${data['grade']}"),
//                     const SizedBox(height: 15),
//                     const Text("Authorized Signature: ___________",
//                         style: TextStyle(fontStyle: FontStyle.italic)),
//                   ],
//                 ),
//               ),
//             ),
//           );
//         },
//       ),
//     );
//   }
// }

// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';

// class StudentMarksheetView extends StatelessWidget {
//   const StudentMarksheetView({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final user = FirebaseAuth.instance.currentUser;

//     return Scaffold(
//       appBar: AppBar(title: const Text("My Marksheet")),
//       body: FutureBuilder<DocumentSnapshot>(
//         future: FirebaseFirestore.instance
//             .collection('marksheets')
//             .doc(user!.uid)
//             .get(),
//         builder: (context, snapshot) {
//           if (snapshot.connectionState == ConnectionState.waiting) {
//             return const Center(child: CircularProgressIndicator());
//           }

//           if (!snapshot.hasData || !snapshot.data!.exists) {
//             return const Center(
//               child: Text("No marks found for your account."),
//             );
//           }

//           final data = snapshot.data!.data() as Map<String, dynamic>;
//           final marks = Map<String, dynamic>.from(data['marks']);

//           return Padding(
//             padding: const EdgeInsets.all(16),
//             child: Card(
//               elevation: 5,
//               shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(15)),
//               child: Padding(
//                 padding: const EdgeInsets.all(20),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.center,
//                   children: [
//                     const Text(
//                       "COLLEGE OF ENGINEERING",
//                       style: TextStyle(
//                           fontSize: 20, fontWeight: FontWeight.bold),
//                     ),
//                     const SizedBox(height: 10),
//                     Text("Name: ${data['name']}"),
//                     Text("Roll No: ${data['roll_no']}"),
//                     const Divider(thickness: 2),
//                     const SizedBox(height: 10),
//                     ...marks.entries.map((e) => Row(
//                           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                           children: [
//                             Text(e.key),
//                             Text("${e.value}/100"),
//                           ],
//                         )),
//                     const Divider(thickness: 2),
//                     Text("Total: ${data['total']}"),
//                     Text(
//                         "Percentage: ${data['percentage'].toStringAsFixed(2)}%"),
//                     Text("Grade: ${data['grade']}"),
//                     const SizedBox(height: 15),
//                     const Text("Authorized Signature: ___________",
//                         style: TextStyle(fontStyle: FontStyle.italic)),
//                   ],
//                 ),
//               ),
//             ),
//           );
//         },
//       ),
//     );
//   }
// }
