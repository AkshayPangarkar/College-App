import 'package:flutter/material.dart';
import 'package:firebasepractice/Create.dart';
import 'package:firebasepractice/student/notic_viewer.dart';
import 'package:firebasepractice/student/student_fee_receipt_view.dart';
import 'student_marksheet_view.dart';

class StudentHomePage extends StatelessWidget {
  final String email;

  const StudentHomePage({
    super.key,
    required this.email,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),

      // AppBar
      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Student Dashboard",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFF6A11CB),
                Color(0xFF2575FC),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),

      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // Welcome Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(25),
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF6A11CB),
                      Color(0xFF2575FC),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.deepPurple.withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 35,
                      backgroundColor: Colors.white,
                      child: Icon(
                        Icons.person,
                        size: 40,
                        color: Colors.deepPurple,
                      ),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Welcome Back 👋",
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            email,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    )
                  ],
                ),
              ),

              const SizedBox(height: 25),

              // Dashboard Title
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Quick Access",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ),

              const SizedBox(height: 15),

              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 15,
                mainAxisSpacing: 15,
                childAspectRatio: 1.05,
                children: [
                  _buildCard(
                    context,
                    "View Marksheet",
                    Icons.school,
                    Colors.indigo,
                        () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const StudentMarksheet(),
                        ),
                      );
                    },
                  ),

                  _buildCard(
                    context,
                    "Register Student",
                    Icons.person_add_alt_1,
                    Colors.purple,
                        () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const Create(),
                        ),
                      );
                    },
                  ),

                  _buildCard(
                    context,
                    "Fee Receipt",
                    Icons.receipt_long,
                    Colors.green,
                        () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const StudentFeeReceipt(),
                        ),
                      );
                    },
                  ),

                  _buildCard(
                    context,
                    "College Notices",
                    Icons.campaign,
                    Colors.orange,
                        () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const StudentNoticePage(),
                        ),
                      );
                    },
                  ),

                  _buildCard(
                    context,
                    "Logout",
                    Icons.logout,
                    Colors.red,
                        () {
                      Navigator.pop(context);
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  static Widget _buildCard(
      BuildContext context,
      String title,
      IconData icon,
      Color color,
      VoidCallback onTap,
      ) {
    return InkWell(
      borderRadius: BorderRadius.circular(25),
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(25),
          gradient: LinearGradient(
            colors: [
              color.withOpacity(0.8),
              color,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.35),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: Colors.white.withOpacity(0.2),
                child: Icon(
                  icon,
                  size: 32,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 15),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
// import 'package:firebasepractice/admin/fee_receipt_page.dart';
// import 'package:firebasepractice/student/notic_viewer.dart';
// import 'package:firebasepractice/student/student_fee_receipt_view.dart';
// import 'package:flutter/material.dart';
// import 'student_marksheet_view.dart';
// import 'package:firebasepractice/Create.dart';
// //import 'package:firebasepractice/student/notice_view_page.dart';
//
// class StudentHomePage extends StatelessWidget {
//   final String email;
//   const StudentHomePage({super.key, required this.email});
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF8EFFF),
//       appBar: AppBar(
//         title: const Text("Student Dashboard"),
//         backgroundColor: Colors.deepPurple,
//         centerTitle: true,
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(20),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               "Welcome, $email",
//               style: const TextStyle(
//                 fontSize: 18,
//                 fontWeight: FontWeight.w600,
//                 color: Colors.deepPurple,
//               ),
//             ),
//             const SizedBox(height: 25),
//             Expanded(
//               child: GridView.count(
//                 crossAxisCount: 2,
//                 crossAxisSpacing: 15,
//                 mainAxisSpacing: 15,
//                 children: [
//                   _buildCard(
//                     context,
//                     "View Marksheet",
//                     Icons.school,
//                     Colors.deepPurpleAccent,
//                     () {
//                       Navigator.push(
//                         context,
//                         MaterialPageRoute(builder: (_) => const StudentMarksheet()),
//                       );
//                     },
//                   ),
//                   _buildCard(
//                     context,
//                     "Register Student",
//                     Icons.person_add,
//                     Colors.purple,
//                     () {
//                       Navigator.push(
//                         context,
//                         MaterialPageRoute(builder: (_) => const Create()),
//                       );
//                     },
//                   ),
//                   _buildCard(
//                     context,
//                     "Student Fee Reciept",
//                     Icons.person_add,
//                     Colors.purple,
//                     () {
//                       Navigator.push(
//                         context,
//                         MaterialPageRoute(builder: (_) => const StudentFeeReceipt()),
//                       );
//                     },
//                   ),
//                   _buildCard(
//                     context,
//                     "College Notices",
//                     Icons.picture_as_pdf,
//                     Colors.teal,
//                     () {
//                       Navigator.push(
//                         context,
//                         MaterialPageRoute(builder: (_) => const StudentNoticePage()),
//                       );
//                     },
//                   ),
//                   _buildCard(
//                     context,
//                     "Logout",
//                     Icons.logout,
//                     Colors.redAccent,
//                     () {
//                       Navigator.pop(context);
//                     },
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildCard(
//       BuildContext context, String title, IconData icon, Color color, VoidCallback onTap) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Card(
//         elevation: 5,
//         shadowColor: Colors.black26,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
//         child: Container(
//           decoration: BoxDecoration(
//             gradient: LinearGradient(
//               colors: [color.withOpacity(0.8), color],
//               begin: Alignment.topLeft,
//               end: Alignment.bottomRight,
//             ),
//             borderRadius: BorderRadius.circular(20),
//           ),
//           child: Center(
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Icon(icon, size: 45, color: Colors.white),
//                 const SizedBox(height: 10),
//                 Text(
//                   title,
//                   textAlign: TextAlign.center,
//                   style: const TextStyle(
//                     color: Colors.white,
//                     fontWeight: FontWeight.bold,
//                     fontSize: 15,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

// import 'package:firebasepractice/Create.dart';
// import 'package:firebasepractice/student/regestration_page.dart';
// import 'package:flutter/material.dart';
// import 'student_marksheet_view.dart' hide StudentMarksheet;


// class StudentHomePage extends StatelessWidget {
//   final String email;
//   const StudentHomePage({super.key, required this.email});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text("Student Dashboard")),
//       body: Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             ElevatedButton(
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: Colors.deepPurple,
//                 padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 14),
//               ),
//               onPressed: () {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (_) => const StudentMarksheet()),
//                 );
//               },
//               child: Text("View Marksheet for $email"),
//             ),
//             const SizedBox(height: 20), // spacing between buttons
//             ElevatedButton(
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: Colors.deepPurple,
//                 padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 14),
//               ),
//               onPressed: () {
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(builder: (_) => Create()),
//                 );
//               },
//               child: const Text(
//                 "Register New Student",
//                 style: TextStyle(color: Colors.white),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
