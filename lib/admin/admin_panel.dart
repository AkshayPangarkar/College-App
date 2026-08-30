import 'package:flutter/material.dart';
import 'package:firebasepractice/admin/academic_material_page.dart';
import 'package:firebasepractice/admin/fee_receipt_page.dart';
import 'package:firebasepractice/admin/notice_page.dart';
import 'package:firebasepractice/admin/upload_marksheet_page.dart';

class HomePage extends StatelessWidget {
  final String email;

  const HomePage({
    super.key,
    required this.email,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),

      appBar: AppBar(
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Admin Dashboard",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFF6A11CB),
                Color(0xFF2575FC),
              ],
            ),
          ),
        ),
      ),

      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [

              // Admin Profile Card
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
                        Icons.admin_panel_settings,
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
                            "Welcome Admin 👋",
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
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.logout,
                        color: Colors.white,
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Admin Controls",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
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
                childAspectRatio: 1.0,
                children: [

                  _buildCard(
                    context,
                    "Marksheet",
                    Icons.upload_file,
                    Colors.purple,
                    "Upload & Manage Results",
                        () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => UploadMarksheet(),
                        ),
                      );
                    },
                  ),

                  _buildCard(
                    context,
                    "Notice",
                    Icons.campaign,
                    Colors.teal,
                    "Post College Notices",
                        () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AdminNoticePage(),
                        ),
                      );
                    },
                  ),

                  _buildCard(
                    context,
                    "Materials",
                    Icons.menu_book,
                    Colors.orange,
                    "Upload Study Material",
                        () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                          const AcademicMaterialPage(),
                        ),
                      );
                    },
                  ),

                  _buildCard(
                    context,
                    "Fee Receipt",
                    Icons.receipt_long,
                    Colors.blue,
                    "Manage Fee Receipts",
                        () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                          const FeeReceiptPage(),
                        ),
                      );
                    },
                  ),
                ],
              ),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  icon: const Icon(Icons.logout),
                  label: const Text(
                    "Logout",
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.white,
                    ),
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                  },
                ),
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
      String subtitle,
      VoidCallback onTap,
      ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(25),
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
              const SizedBox(height: 12),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
// import 'package:firebasepractice/admin/academic_material_page.dart';
// import 'package:firebasepractice/admin/fee_receipt_page.dart';
// import 'package:firebasepractice/admin/notice_page.dart';
// import 'package:firebasepractice/student/regestration_page.dart';
// import 'package:firebasepractice/admin/upload_marksheet_page.dart';
// import 'package:flutter/material.dart';
// // Import your pages
//
// class HomePage extends StatelessWidget {
//   final String email;
//   const HomePage({super.key, required this.email});
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text("Admin Panel"),
//         centerTitle: true,
//         backgroundColor: Colors.deepPurple,
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.logout),
//             onPressed: () {
//               Navigator.pop(context);
//             },
//           ),
//         ],
//       ),
//       backgroundColor: const Color(0xFFF8EFFF),
//       body: Padding(
//         padding: const EdgeInsets.all(20.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.center,
//           children: [
//             Text(
//               "Welcome, $email",
//               style: const TextStyle(
//                 fontSize: 18,
//                 fontWeight: FontWeight.w500,
//               ),
//             ),
//             const SizedBox(height: 30),
//
//             // 4 Card Grid Layout with Navigation
//             Expanded(
//               child: GridView.count(
//                 crossAxisCount: 2,
//                 crossAxisSpacing: 15,
//                 mainAxisSpacing: 15,
//                 children: [
//                   _buildCard(
//                     context,
//                     "Marksheet",
//                     Icons.upload_file,
//                     Colors.purpleAccent,
//                     () {
//                       Navigator.push(
//                         context,
//                         MaterialPageRoute(builder: (_) => UploadMarksheet()),
//                       );
//                     },
//                     "Manage or view marksheet",
//                   ),
// //                   _buildCard(
// //   context,
// //   "Register Student",
// //   Icons.person_add,
// //   Colors.green,
// //   () {
// //     Navigator.push(
// //       context,
// //       MaterialPageRoute(builder: (_) => const RegistrationPage()),
// //     );
// //   },
// //   "Add new students manually",
// // ),
//
//                   _buildCard(
//                     context,
//                     "Notice",
//                     Icons.announcement,
//                     Colors.teal,
//                     () {
//                       Navigator.push(
//                         context,
//                         MaterialPageRoute(builder: (_) =>const AdminNoticePage()),
//                       );
//                     },
//                     "View or post college notices",
//                   ),
//                   _buildCard(
//                     context,
//                     "Academic Material",
//                     Icons.menu_book,
//                     Colors.orangeAccent,
//                     () {
//                       Navigator.push(
//                         context,
//                         MaterialPageRoute(builder: (_) => const AcademicMaterialPage()),
//                       );
//                     },
//                     "Study materials and notes",
//                   ),
//                   _buildCard(
//                     context,
//                     "Fee Receipt",
//                     Icons.receipt_long,
//                     Colors.blueAccent,
//                     () {
//                       Navigator.push(
//                         context,
//                         MaterialPageRoute(builder: (_) => const FeeReceiptPage()),
//                       );
//                     },
//                     "Fee payment and receipts",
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
//   // Card Builder for Grid
//   Widget _buildCard(BuildContext context, String title, IconData icon,
//       Color color, VoidCallback onTap, String subtitle) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Card(
//         elevation: 6,
//         shadowColor: Colors.black38,
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(20),
//         ),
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
//                   style: const TextStyle(
//                     fontSize: 16,
//                     color: Colors.white,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//                 const SizedBox(height: 5),
//                 Padding(
//                   padding: const EdgeInsets.symmetric(horizontal: 8),
//                   child: Text(
//                     subtitle,
//                     textAlign: TextAlign.center,
//                     style: TextStyle(
//                       fontSize: 12,
//                       color: Colors.white.withOpacity(0.9),
//                     ),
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

// import 'package:flutter/material.dart';

// class HomePage extends StatelessWidget {
//   final String email;
//   const HomePage({super.key, required this.email});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text("Admin Panel"),
//         centerTitle: true,
//         backgroundColor: Colors.deepPurple,
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.logout),
//             onPressed: () {
//               Navigator.pop(context);
//             },
//           ),
//         ],
//       ),
//       backgroundColor: const Color(0xFFF8EFFF),
//       body: Padding(
//         padding: const EdgeInsets.all(20.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.center,
//           children: [
//             Text(
//               "Welcome, $email",
//               style: const TextStyle(
//                 fontSize: 18,
//                 fontWeight: FontWeight.w500,
//               ),
//             ),
//             const SizedBox(height: 30),

//             // Only 4 Card Grid Layout
//             Expanded(
//               child: GridView.count(
//                 crossAxisCount: 2,
//                 crossAxisSpacing: 15,
//                 mainAxisSpacing: 15,
//                 children: [
//                   _buildCard(
//                     context,
//                     "Marksheet",
//                     Icons.upload_file,
//                     Colors.purpleAccent,
//                     () {}, // Action or page here
//                     "Manage or view marksheet",
//                   ),
//                   _buildCard(
//                     context,
//                     "Notice",
//                     Icons.announcement,
//                     Colors.teal,
//                     () {}, // Action or page here
//                     "View or post college notices",
//                   ),
//                   _buildCard(
//                     context,
//                     "Academic Material",
//                     Icons.menu_book,
//                     Colors.orangeAccent,
//                     () {}, // Action or page here
//                     "Study materials and notes",
//                   ),
//                   _buildCard(
//                     context,
//                     "Fee Receipt",
//                     Icons.receipt_long,
//                     Colors.blueAccent,
//                     () {}, // Action or page here
//                     "Fee payment and receipts",
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   // Card Builder for Grid
//   Widget _buildCard(BuildContext context, String title, IconData icon,
//       Color color, VoidCallback onTap, String subtitle) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Card(
//         elevation: 6,
//         shadowColor: Colors.black38,
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(20),
//         ),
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
//                   style: const TextStyle(
//                     fontSize: 16,
//                     color: Colors.white,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//                 const SizedBox(height: 5),
//                 Text(
//                   subtitle,
//                   textAlign: TextAlign.center,
//                   style: TextStyle(
//                     fontSize: 12,
//                     color: Colors.white.withOpacity(0.9),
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

// import 'package:firebasepractice/Uploadmarksheet/academic_material_page.dart';
// import 'package:firebasepractice/Uploadmarksheet/fee_receipt_page.dart';
// import 'package:firebasepractice/Uploadmarksheet/notice_page.dart';
// import 'package:firebasepractice/Uploadmarksheet/upload_marksheet_page.dart';
// import 'package:flutter/material.dart';


// class HomePage extends StatelessWidget {
//   final String email;
//   const HomePage({super.key, required this.email});

//   bool get isAdmin => email.toLowerCase() == 'admin@college.edu';

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text(isAdmin ? "Admin Panel" : "Student Dashboard"),
//         centerTitle: true,
//         backgroundColor: Colors.deepPurple,
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.logout),
//             onPressed: () {
//               Navigator.pop(context);
//             },
//           ),
//         ],
//       ),
//       backgroundColor: const Color(0xFFF8EFFF),
//       body: Padding(
//         padding: const EdgeInsets.all(20.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.center,
//           children: [
//             Text(
//               "Welcome, $email",
//               style: const TextStyle(
//                 fontSize: 18,
//                 fontWeight: FontWeight.w500,
//               ),
//             ),
//             const SizedBox(height: 30),

//             // 🔹 4 Card Grid Layout
//             Expanded(
//               child: GridView.count(
//                 crossAxisCount: 2,
//                 crossAxisSpacing: 15,
//                 mainAxisSpacing: 15,
//                 children: [
//                   _buildCard(
//                     context,
//                     "Marksheet",
//                     Icons.upload_file,
//                     Colors.purpleAccent,
//                     const UploadMarksheetPage(),
//                     "Manage or view marksheet",
//                   ),
//                   _buildCard(
//                     context,
//                     "Notice",
//                     Icons.announcement,
//                     Colors.teal,
//                     const NoticePage(),
//                     "View or post college notices",
//                   ),
//                   _buildCard(
//                     context,
//                     "Academic Material",
//                     Icons.menu_book,
//                     Colors.orangeAccent,
//                     const AcademicMaterialPage(),
//                     "Study materials and notes",
//                   ),
//                   _buildCard(
//                     context,
//                     "Fee Receipt",
//                     Icons.receipt_long,
//                     Colors.blueAccent,
//                     const FeeReceiptPage(),
//                     "Fee payment and receipts",
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   // 🔹 Reusable Card Builder
//   Widget _buildCard(BuildContext context, String title, IconData icon,
//       Color color, Widget page, String subtitle) {
//     return GestureDetector(
//       onTap: () {
//         Navigator.push(
//           context,
//           MaterialPageRoute(builder: (_) => page),
//         );
//       },
//       child: Card(
//         elevation: 6,
//         shadowColor: Colors.black38,
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(20),
//         ),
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
//                   style: const TextStyle(
//                     fontSize: 16,
//                     color: Colors.white,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//                 const SizedBox(height: 5),
//                 Text(
//                   subtitle,
//                   textAlign: TextAlign.center,
//                   style: TextStyle(
//                     fontSize: 12,
//                     color: Colors.white.withOpacity(0.9),
//                   ),
//                 ),
//                 if (isAdmin)
//                   const Padding(
//                     padding: EdgeInsets.only(top: 8.0),
//                     child: Icon(Icons.admin_panel_settings,
//                         color: Colors.white70, size: 20),
//                   ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

