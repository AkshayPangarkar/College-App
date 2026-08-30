import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class StudentNoticePage extends StatefulWidget {
  const StudentNoticePage({super.key});
  @override
  State<StudentNoticePage> createState() => _StudentNoticePageState();
}

class _StudentNoticePageState extends State<StudentNoticePage> {
  String _filter = 'All';
  final _filters = ['All', 'Exam', 'Academic', 'Urgent', 'Event'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8EFFF),
      appBar: AppBar(
        title: const Text('Notice Board'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Filter chips
          SizedBox(
            height: 48,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: _filters.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final f = _filters[i];
                final active = f == _filter;
                return ChoiceChip(
                  label: Text(f),
                  selected: active,
                  onSelected: (_) => setState(() => _filter = f),
                  selectedColor: Colors.deepPurple,
                  labelStyle: TextStyle(
                    color: active ? Colors.white : Colors.black87,
                    fontSize: 13,
                  ),
                );
              },
            ),
          ),

          // Notices list
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('notices')
                  .orderBy('postedAt', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(child: Text('Something went wrong'));
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                var docs = snapshot.data!.docs;

                // Apply filter
                if (_filter != 'All') {
                  docs = docs.where((d) {
                    final data = d.data() as Map<String, dynamic>;
                    return (data['category'] ?? '') == _filter;
                  }).toList();
                }

                if (docs.isEmpty) {
                  return const Center(child: Text('No notices found'));
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: docs.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, i) {
                    final data = docs[i].data() as Map<String, dynamic>;
                    return _NoticeCard(data: data);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _NoticeCard extends StatelessWidget {
  final Map<String, dynamic> data;
  const _NoticeCard({required this.data});

  @override
  Widget build(BuildContext context) {
    final isUrgent = data['isUrgent'] == true;
    final hasPdf = data['pdfUrl'] != null;
    final ts = data['postedAt'] as Timestamp?;
    final date = ts != null
        ? '${ts.toDate().day} ${_month(ts.toDate().month)} ${ts.toDate().year}'
        : 'Recently';

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isUrgent
              ? Colors.red.shade200
              : Colors.deepPurple.shade100,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  data['title'] ?? '',
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w600),
                ),
              ),
              if (isUrgent)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text('Urgent',
                      style: TextStyle(
                          fontSize: 11,
                          color: Colors.red.shade700,
                          fontWeight: FontWeight.w600)),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(date,
              style: const TextStyle(fontSize: 12, color: Colors.black38)),
          const SizedBox(height: 8),
          Text(
            data['description'] ?? '',
            style: const TextStyle(
                fontSize: 13, color: Colors.black54, height: 1.5),
          ),
          if (hasPdf) ...[
            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.picture_as_pdf,
                        size: 16, color: Colors.green.shade700),
                    const SizedBox(width: 4),
                    Text(
                      data['pdfName'] ?? 'attachment.pdf',
                      style: TextStyle(
                          fontSize: 12, color: Colors.green.shade700),
                    ),
                  ],
                ),
                TextButton.icon(
                  onPressed: () async {
                    final url = Uri.parse(data['pdfUrl']);
                    if (await canLaunchUrl(url)) {
                      await launchUrl(url,
                          mode: LaunchMode.externalApplication);
                    }
                  },
                  icon: const Icon(Icons.download, size: 16),
                  label: const Text('Download'),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.deepPurple,
                    padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  String _month(int m) => [
    '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ][m];
}
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';
// import 'package:url_launcher/url_launcher.dart';
//
// class NoticeViewPage extends StatelessWidget {
//   const NoticeViewPage({super.key});
//
//   Future<void> _openPdf(String url) async {
//     final uri = Uri.parse(url);
//     if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
//       throw Exception('Could not open PDF');
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("College Notices"),
//         backgroundColor: Colors.deepPurple,
//       ),
//       body: StreamBuilder<QuerySnapshot>(
//         stream: FirebaseFirestore.instance
//             .collection("notices")
//             .orderBy("uploadedAt", descending: true)
//             .snapshots(),
//         builder: (context, snapshot) {
//           if (snapshot.connectionState == ConnectionState.waiting) {
//             return const Center(child: CircularProgressIndicator());
//           }
//
//           if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
//             return const Center(child: Text("No notices uploaded yet."));
//           }
//
//           final notices = snapshot.data!.docs;
//
//           return ListView.builder(
//             itemCount: notices.length,
//             itemBuilder: (context, index) {
//               final notice = notices[index].data() as Map<String, dynamic>;
//               return Card(
//                 margin: const EdgeInsets.all(10),
//                 child: ListTile(
//                   leading:
//                       const Icon(Icons.picture_as_pdf, color: Colors.redAccent),
//                   title: Text(notice["name"] ?? "Untitled"),
//                   subtitle: Text(
//                     notice["uploadedAt"] != null
//                         ? notice["uploadedAt"].toDate().toString()
//                         : "No Date",
//                   ),
//                   trailing: IconButton(
//                     icon: const Icon(Icons.open_in_new),
//                     onPressed: () => _openPdf(notice["url"]),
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
