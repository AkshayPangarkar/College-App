import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AdminNoticePage extends StatefulWidget {
  const AdminNoticePage({super.key});
  @override
  State<AdminNoticePage> createState() => _AdminNoticePageState();
}

class _AdminNoticePageState extends State<AdminNoticePage> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  String _category = 'Academic';
  bool _isUrgent = false;
  bool _isUploading = false;
  double _progress = 0;

  Uint8List? _pdfBytes;
  String? _pdfName;

  final _categories = ['Academic', 'Exam', 'Event', 'Fee / Finance', 'Urgent'];

  Future<void> _pickPdf() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
      withData: true,
    );
    if (result == null) return;
    setState(() {
      _pdfBytes = result.files.first.bytes;
      _pdfName = result.files.first.name;
    });
  }

  Future<void> _publish() async {
    final title = _titleController.text.trim();
    final desc = _descController.text.trim();

    if (title.isEmpty || desc.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Title and description are required')),
      );
      return;
    }

    setState(() { _isUploading = true; _progress = 0; });

    String? pdfUrl;

    try {
      // Upload PDF if attached
      if (_pdfBytes != null && _pdfName != null) {
        final ref = FirebaseStorage.instance
            .ref('notices/${DateTime.now().millisecondsSinceEpoch}_$_pdfName');
        final task = ref.putData(_pdfBytes!);

        task.snapshotEvents.listen((snap) {
          setState(() {
            _progress = snap.bytesTransferred / snap.totalBytes;
          });
        });

        await task.whenComplete(() async {
          pdfUrl = await ref.getDownloadURL();
        });
      }

      // Save notice to Firestore
      await FirebaseFirestore.instance.collection('notices').add({
        'title': title,
        'description': desc,
        'category': _isUrgent ? 'Urgent' : _category,
        'isUrgent': _isUrgent,
        'pdfUrl': pdfUrl,        // null if no PDF
        'pdfName': _pdfName,
        'postedAt': FieldValue.serverTimestamp(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Notice published!')),
      );

      // Reset form
      _titleController.clear();
      _descController.clear();
      setState(() {
        _pdfBytes = null;
        _pdfName = null;
        _isUrgent = false;
        _isUploading = false;
      });
    } catch (e) {
      setState(() => _isUploading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8EFFF),
      appBar: AppBar(
        title: const Text('Post Notice'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: _isUploading
          ? Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(value: _pdfBytes != null ? _progress : null),
            const SizedBox(height: 12),
            Text(_pdfBytes != null
                ? '${(_progress * 100).toStringAsFixed(0)}% uploading PDF...'
                : 'Publishing...'),
          ],
        ),
      )
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _field('Title', _titleController, 'e.g. End semester exam schedule'),
            const SizedBox(height: 12),
            const Text('Category', style: TextStyle(fontSize: 13, color: Colors.black54)),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              value: _category,
              decoration: _inputDecoration(),
              items: _categories
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (v) => setState(() => _category = v!),
            ),
            const SizedBox(height: 12),
            _field('Description', _descController,
                'Write the full notice here...', maxLines: 5),
            const SizedBox(height: 12),

            // PDF picker
            GestureDetector(
              onTap: _pickPdf,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.deepPurple.shade200, style: BorderStyle.solid),
                  borderRadius: BorderRadius.circular(10),
                  color: Colors.deepPurple.shade50,
                ),
                child: Column(
                  children: [
                    Icon(Icons.picture_as_pdf_outlined,
                        size: 32, color: Colors.deepPurple.shade300),
                    const SizedBox(height: 6),
                    Text(
                      _pdfName ?? 'Tap to attach a PDF (optional)',
                      style: TextStyle(
                        fontSize: 13,
                        color: _pdfName != null
                            ? Colors.deepPurple
                            : Colors.black45,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 12),
            CheckboxListTile(
              value: _isUrgent,
              onChanged: (v) => setState(() => _isUrgent = v!),
              title: const Text('Mark as urgent'),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _publish,
                icon: const Icon(Icons.send),
                label: const Text('Publish Notice'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(String label, TextEditingController ctrl, String hint,
      {int maxLines = 1}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 13, color: Colors.black54)),
        const SizedBox(height: 6),
        TextFormField(
          controller: ctrl,
          maxLines: maxLines,
          decoration: _inputDecoration().copyWith(hintText: hint),
        ),
      ],
    );
  }

  InputDecoration _inputDecoration() => InputDecoration(
    filled: true,
    fillColor: Colors.white,
    contentPadding:
    const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: Colors.deepPurple.shade100),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: Colors.deepPurple.shade100),
    ),
  );

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }
}
// import 'dart:typed_data';
// import 'package:file_picker/file_picker.dart';
// import 'package:firebase_storage/firebase_storage.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';
//
// class NoticePage extends StatefulWidget {
//   const NoticePage({super.key});
//
//   @override
//   State<NoticePage> createState() => _NoticePageState();
// }
//
// class _NoticePageState extends State<NoticePage> {
//   bool isUploading = false;
//   double uploadProgress = 0.0;
//
//   Future<void> pickAndUploadPdf() async {
//     try {
//       final result = await FilePicker.platform.pickFiles(
//         type: FileType.custom,
//         allowedExtensions: ['pdf'],
//         withData: true, // Required for web
//       );
//
//       if (result == null) return; // user canceled
//
//       final file = result.files.first;
//       final Uint8List? fileBytes = file.bytes;
//       final String fileName = file.name;
//
//       if (fileBytes == null) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text("File data not found")),
//         );
//         return;
//       }
//
//       setState(() {
//         isUploading = true;
//         uploadProgress = 0;
//       });
//
//       // 🔹 Upload to Firebase Storage
//       final ref = FirebaseStorage.instance.ref("notices/$fileName");
//       final uploadTask = ref.putData(fileBytes);
//
//       uploadTask.snapshotEvents.listen((event) {
//         setState(() {
//           uploadProgress =
//               event.bytesTransferred / event.totalBytes;
//         });
//       });
//
//       await uploadTask.whenComplete(() async {
//         final downloadUrl = await ref.getDownloadURL();
//
//         // 🔹 Save metadata to Firestore
//         await FirebaseFirestore.instance.collection("notices").add({
//           "name": fileName,
//           "url": downloadUrl,
//           "uploadedAt": FieldValue.serverTimestamp(),
//         });
//
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text("Notice uploaded successfully!")),
//         );
//
//         setState(() {
//           isUploading = false;
//           uploadProgress = 0;
//         });
//       });
//     } catch (e) {
//       setState(() => isUploading = false);
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("Upload failed: $e")),
//       );
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF8EFFF),
//       appBar: AppBar(
//         title: const Text("Upload Notice (PDF)"),
//         backgroundColor: Colors.deepPurple,
//       ),
//       body: Center(
//         child: isUploading
//             ? Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   const CircularProgressIndicator(),
//                   const SizedBox(height: 15),
//                   Text("${(uploadProgress * 100).toStringAsFixed(0)}% uploaded"),
//                 ],
//               )
//             : ElevatedButton.icon(
//                 onPressed: pickAndUploadPdf,
//                 icon: const Icon(Icons.upload_file),
//                 label: const Text("Select & Upload PDF"),
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Colors.deepPurple,
//                   foregroundColor: Colors.white,
//                   padding:
//                       const EdgeInsets.symmetric(horizontal: 30, vertical: 14),
//                 ),
//               ),
//       ),
//     );
//   }
// }

// import 'dart:typed_data';
// import 'package:file_picker/file_picker.dart';
// import 'package:firebase_storage/firebase_storage.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';

// class NoticePage extends StatefulWidget {
//   const NoticePage({super.key});

//   @override
//   State<NoticePage> createState() => _NoticePageState();
// }

// class _NoticePageState extends State<NoticePage> {
//   bool isUploading = false;

//   // 🔹 Upload PDF as bytes to Firebase Storage
//   Future<String> uploadPdfWeb(String fileName, Uint8List fileBytes) async {
//     final ref = FirebaseStorage.instance.ref().child("notices/$fileName.pdf");
//     await ref.putData(fileBytes);
//     return await ref.getDownloadURL();
//   }

//   // 🔹 Pick and upload PDF file
//   Future<void> pickAndUploadPdf() async {
//     final result = await FilePicker.platform.pickFiles(
//       type: FileType.custom,
//       allowedExtensions: ['pdf'],
//       withData: true, // Required for Web
//     );

//     if (result != null && result.files.isNotEmpty) {
//       setState(() => isUploading = true);

//       String fileName = result.files.first.name;
//       Uint8List? fileBytes = result.files.first.bytes;

//       if (fileBytes == null) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text("Error: File data not found")),
//         );
//         setState(() => isUploading = false);
//         return;
//       }

//       try {
//         // ✅ Upload PDF to Storage
//         final downloadUrl = await uploadPdfWeb(fileName, fileBytes);

//         // ✅ Save metadata in Firestore
//         await FirebaseFirestore.instance.collection("notices").add({
//           "name": fileName,
//           "url": downloadUrl,
//           "uploadedAt": FieldValue.serverTimestamp(),
//         });

//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text("Notice uploaded successfully!")),
//         );
//       } catch (e) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text("Error uploading: $e")),
//         );
//       } finally {
//         setState(() => isUploading = false);
//       }
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Upload Notice (PDF)"),
//         backgroundColor: Colors.deepPurple,
//       ),
//       body: Center(
//         child: isUploading
//             ? const CircularProgressIndicator()
//             : ElevatedButton.icon(
//                 onPressed: pickAndUploadPdf,
//                 icon: const Icon(Icons.upload_file),
//                 label: const Text("Upload PDF Notice"),
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Colors.deepPurple,
//                   foregroundColor: Colors.white,
//                   padding:
//                       const EdgeInsets.symmetric(horizontal: 30, vertical: 14),
//                 ),
//               ),
//       ),
//     );
//   }
// }

// import 'dart:io';

// import 'package:file_picker/file_picker.dart';
// import 'package:firebase_storage/firebase_storage.dart';
// import 'package:flutter/material.dart';

// class NoticePage extends StatelessWidget {
//   const NoticePage({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final FirebaseStorage _firebaseFirestore=FirebaseStorage.instance;
//     Future<String?>uploadPdf(String fileName,File file)async{
//       final reference=FirebaseStorage.instance.ref().child("pdfs/$fileName.pdf");
//       final UploadTask=reference.putFile(file);
//       final downloadLink=await reference.getDownloadURL();
//       return downloadLink;
//     }
//     void pickFile() async{
//       final pickedFile=await FilePicker.platform.pickFiles(
//         type:FileType.custom,
//       allowedExtensions:['pdf']
//       );
//       if(pickedFile!=null){
//         String fileName=pickedFile.files[0].name;

//         File file=File(pickedFile.files[0].path!);
//         final downloadlink =await uploadPdf(fileName, file);
//         _firebaseFirestore.collection("pdfs").add({
//           "name":fileName,
//           "url":downloadlink,
//         });
//       }
//     }
//     return Scaffold(
//       appBar: AppBar(title: const Text("Notice")),
//       body: const Center(
//         child: Text(
//           "This is the Notice upload page",
//           style: TextStyle(fontSize: 18),
//         ),
//       ),
//     );
//   }
// }
