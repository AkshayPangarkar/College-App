import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'login.dart';

class Signuppage extends StatefulWidget {
  const Signuppage({super.key});

  @override
  State<Signuppage> createState() => _SignuppageState();
}

class _SignuppageState extends State<Signuppage> {
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final TextEditingController _confirmPassword = TextEditingController();
  final TextEditingController _name = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _isLoading = false;


  static const _bg          = Color(0xFFF5F7FF);
  static const _surface     = Color(0xFFFFFFFF);
  static const _border      = Color(0xFFDDE3F0);
  static const _accent      = Color(0xFF1A6BFF);
  static const _textPrimary = Color(0xFF0F1923);
  static const _textMuted   = Color(0xFF6B7A99);
  static const _iconColor   = Color(0xFFADB8D0);

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _confirmPassword.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<void> _signUp() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      UserCredential userCredential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
        email: _email.text.trim(),
        password: _password.text.trim(),
      );

      final uid = userCredential.user!.uid;
      final firestore = FirebaseFirestore.instance;

     
      final counterRef = firestore.collection('meta').doc('studentCounter');
      int rollNo = 0;

      await firestore.runTransaction((txn) async {
        final snapshot = await txn.get(counterRef);
        rollNo = (snapshot.exists ? (snapshot['count'] as int) : 0) + 1;
        txn.set(counterRef, {'count': rollNo});
      });

      await firestore.collection('students').doc(uid).set({
        'uid': uid,
        'email': _email.text.trim(),
        'name': _name.text.trim(),
        'roll_no': rollNo,
        'createdAt': FieldValue.serverTimestamp(),
        'marks': {},
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Account created successfully"),
          backgroundColor: _accent,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginPage()),
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message ?? "Signup failed"),
          backgroundColor: const Color(0xFFFFEEEE),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Widget _buildField({
    required String label,
    required TextEditingController controller,
    required IconData prefixIcon,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
    bool isPassword = false,
    bool isConfirmPassword = false,
    String? Function(String?)? validator,
  }) {
    final obscure = isConfirmPassword ? _obscureConfirm : (isPassword ? _obscurePassword : false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: _textMuted,
            letterSpacing: 1.1,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          obscureText: obscure,
          style: const TextStyle(color: _textPrimary, fontSize: 14),
          validator: validator,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: _iconColor, fontSize: 14),
            filled: true,
            fillColor: _surface,
            prefixIcon: Icon(prefixIcon, color: _iconColor, size: 20),
            suffixIcon: (isPassword || isConfirmPassword)
                ? IconButton(
              icon: Icon(
                obscure
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                color: _iconColor,
                size: 20,
              ),
              onPressed: () => setState(() {
                if (isConfirmPassword) {
                  _obscureConfirm = !_obscureConfirm;
                } else {
                  _obscurePassword = !_obscurePassword;
                }
              }),
            )
                : null,
            contentPadding:
            const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: _border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: _border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: _accent, width: 1.5),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE24B4A)),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE24B4A), width: 1.5),
            ),
            errorStyle: const TextStyle(color: Color(0xFFE24B4A), fontSize: 12),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Logo mark ──
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: _accent,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.school_outlined,
                    color: Colors.white, size: 26),
              ),

              const SizedBox(height: 32),

              // ── Heading ──
              const Text(
                "Create account",
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w600,
                  color: _textPrimary,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                "Register to get started",
                style: TextStyle(fontSize: 14, color: _textMuted),
              ),

              const SizedBox(height: 40),

              // ── Form ──
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    _buildField(
                      label: "Full Name",
                      controller: _name,
                      prefixIcon: Icons.person_outline_rounded,
                      hint: "Your full name",
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return "Enter your name";
                        return null;
                      },
                    ),

                    const SizedBox(height: 20),

                    _buildField(
                      label: "Email Address",
                      controller: _email,
                      prefixIcon: Icons.mail_outline_rounded,
                      hint: "you@college.edu",
                      keyboardType: TextInputType.emailAddress,
                      validator: (v) {
                        if (v == null || v.isEmpty) return "Enter your email";
                        if (!v.contains('@')) return "Enter a valid email";
                        return null;
                      },
                    ),

                    const SizedBox(height: 20),

                    _buildField(
                      label: "Password",
                      controller: _password,
                      prefixIcon: Icons.lock_outline_rounded,
                      hint: "Min. 6 characters",
                      isPassword: true,
                      validator: (v) {
                        if (v == null || v.isEmpty) return "Enter a password";
                        if (v.length < 6) return "Minimum 6 characters";
                        return null;
                      },
                    ),

                    const SizedBox(height: 20),

                    _buildField(
                      label: "Confirm Password",
                      controller: _confirmPassword,
                      prefixIcon: Icons.lock_outline_rounded,
                      hint: "Re-enter password",
                      isConfirmPassword: true,
                      validator: (v) {
                        if (v != _password.text) return "Passwords do not match";
                        return null;
                      },
                    ),

                    const SizedBox(height: 32),

                    // ── Sign up button ──
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _signUp,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _accent,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: _accent.withOpacity(0.5),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: _isLoading
                            ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                            : const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "Create Account",
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(width: 8),
                            Icon(Icons.arrow_forward_rounded, size: 18),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // ── Divider ──
                    Row(
                      children: [
                        const Expanded(child: Divider(color: _border)),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Text(
                            "or",
                            style: TextStyle(color: _iconColor, fontSize: 13),
                          ),
                        ),
                        const Expanded(child: Divider(color: _border)),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // ── Login link ──
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          "Already have an account?",
                          style: TextStyle(color: _textMuted, fontSize: 14),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(builder: (_) => const LoginPage()),
                          ),
                          style: TextButton.styleFrom(
                            foregroundColor: _accent,
                            minimumSize: Size.zero,
                            padding: const EdgeInsets.only(left: 6),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: const Text(
                            "Sign in",
                            style: TextStyle(
                                fontSize: 14, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';
// import 'login.dart';
//
// class Signuppage extends StatelessWidget {
//   Signuppage({super.key});
//
//   final TextEditingController _email = TextEditingController();
//   final TextEditingController _password = TextEditingController();
//   final TextEditingController _confirmPassword = TextEditingController();
//   final Color backgroundColor = const Color(0xFFF84561);
//   final GlobalKey<FormState> _key = GlobalKey<FormState>();
//
//   Future<void> _signUp(BuildContext context) async {
//     if (_key.currentState!.validate()) {
//       try {
//         // 🔹 Create Firebase Auth account
//         UserCredential userCredential = await FirebaseAuth.instance
//             .createUserWithEmailAndPassword(
//           email: _email.text.trim(),
//           password: _password.text.trim(),
//         );
//
//         final uid = userCredential.user!.uid;
//         final firestore = FirebaseFirestore.instance;
//
//         // 🔹 Fetch total number of registered students to assign roll number
//         final querySnapshot = await firestore.collection('students').get();
//         final rollNo = querySnapshot.docs.length + 1;
//
//         // 🔹 Save student info to Firestore
//         await firestore.collection('students').doc(uid).set({
//           'uid': uid,
//           'email': _email.text.trim(),
//           'name': _email.text.split('@')[0], // use email prefix as name
//           'roll_no': rollNo,
//           'createdAt': FieldValue.serverTimestamp(),
//           'marks': {}, // marks added later by admin
//         });
//
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text("Account created successfully")),
//         );
//
//         Navigator.pushReplacement(
//           context,
//           MaterialPageRoute(builder: (context) => LoginPage()),
//         );
//       } on FirebaseAuthException catch (e) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text(e.message ?? "Signup failed")),
//         );
//       }
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return SafeArea(
//       child: Scaffold(
//         backgroundColor: backgroundColor,
//         body: SingleChildScrollView(
//           padding: const EdgeInsets.all(25),
//           child: Form(
//             key: _key,
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 const SizedBox(height: 60),
//                 const Center(
//                   child: Text(
//                     "Student Registration",
//                     style: TextStyle(
//                         fontSize: 28,
//                         fontWeight: FontWeight.bold,
//                         color: Colors.white),
//                   ),
//                 ),
//                 const SizedBox(height: 40),
//                 const Text("Email",
//                     style:
//                         TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
//                 TextFormField(
//                   controller: _email,
//                   validator: (value) {
//                     if (value == null ||
//                         value.isEmpty ||
//                         !value.contains("@")) {
//                       return "Enter a valid email";
//                     }
//                     return null;
//                   },
//                   decoration: const InputDecoration(
//                     hintText: "Enter Email",
//                     border: UnderlineInputBorder(),
//                   ),
//                 ),
//                 const SizedBox(height: 20),
//                 const Text("Password",
//                     style:
//                         TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
//                 TextFormField(
//                   controller: _password,
//                   obscureText: true,
//                   validator: (value) {
//                     if (value == null || value.length < 6) {
//                       return "Minimum 6 characters required";
//                     }
//                     return null;
//                   },
//                   decoration: const InputDecoration(
//                     hintText: "Enter Password",
//                     border: UnderlineInputBorder(),
//                   ),
//                 ),
//                 const SizedBox(height: 20),
//                 const Text("Confirm Password",
//                     style:
//                         TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
//                 TextFormField(
//                   controller: _confirmPassword,
//                   obscureText: true,
//                   validator: (value) {
//                     if (value != _password.text) {
//                       return "Passwords do not match";
//                     }
//                     return null;
//                   },
//                   decoration: const InputDecoration(
//                     hintText: "Re-enter Password",
//                     border: UnderlineInputBorder(),
//                   ),
//                 ),
//                 const SizedBox(height: 40),
//                 ElevatedButton(
//                   onPressed: () => _signUp(context),
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.white,
//                     foregroundColor: backgroundColor,
//                     minimumSize: const Size(double.infinity, 50),
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(30),
//                     ),
//                   ),
//                   child: const Text("Sign Up",
//                       style: TextStyle(
//                           fontWeight: FontWeight.bold, fontSize: 18)),
//                 ),
//                 const SizedBox(height: 20),
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     const Text("Already have an account? "),
//                     GestureDetector(
//                       onTap: () {
//                         Navigator.pushReplacement(
//                           context,
//                           MaterialPageRoute(builder: (_) => LoginPage()),
//                         );
//                       },
//                       child: Text("Login",
//                           style: TextStyle(
//                               color: backgroundColor,
//                               fontWeight: FontWeight.bold)),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';
// import 'login.dart';

// class Signuppage extends StatelessWidget {
//   Signuppage({super.key});

//   final TextEditingController _email = TextEditingController();
//   final TextEditingController _password = TextEditingController();
//   final TextEditingController _confirmPassword = TextEditingController();
//   final Color backgroundColor = const Color(0xFFF84561);
//   final GlobalKey<FormState> _key = GlobalKey<FormState>();
// Future<void> _signUp(BuildContext context) async {
//   if (_key.currentState!.validate()) {
//     try {
//       // 🔹 Create Auth account
//       UserCredential userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
//         email: _email.text.trim(),
//         password: _password.text.trim(),
//       );

//       // 🔹 Save user info in Firestore
//       await FirebaseFirestore.instance
//           .collection('students')
//           .doc(userCredential.user!.uid)
//           .set({
//         'email': _email.text.trim(),
//         'createdAt': FieldValue.serverTimestamp(),
//       });

//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Account created successfully")),
//       );

//       Navigator.pushReplacement(
//         context,
//         MaterialPageRoute(builder: (context) => LoginPage()),
//       );
//     } on FirebaseAuthException catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text(e.message ?? "Signup failed")),
//       );
//     }
//   }
// }

// //   Future<void> _signUp(BuildContext context) async {
// //   if (_key.currentState!.validate()) {
// //     try {
// //       // Create user in Firebase Auth
// //       UserCredential userCredential =
// //           await FirebaseAuth.instance.createUserWithEmailAndPassword(
// //         email: _email.text.trim(),
// //         password: _password.text.trim(),
// //       );

// //       // Save user data in Firestore under "students"
// //       final uid = userCredential.user!.uid;
// //       final firestore = FirebaseFirestore.instance;

// //       // Fetch total number of registered students to assign roll number
// //       final querySnapshot = await firestore.collection('students').get();
// //       final rollNo = querySnapshot.docs.length + 1;

// //       await firestore.collection('students').doc(uid).set({
// //         'uid': uid,
// //         'email': _email.text.trim(),
// //         'name': _email.text.split('@')[0], // use email prefix as name
// //         'roll_no': rollNo,
// //         'createdAt': FieldValue.serverTimestamp(),
// //         'marks': {}, // empty marks object to be updated later by admin
// //       });

// //       ScaffoldMessenger.of(context).showSnackBar(
// //         const SnackBar(content: Text("Account created successfully")),
// //       );

// //       Navigator.pushReplacement(
// //         context,
// //         MaterialPageRoute(builder: (context) => LoginPage()),
// //       );
// //     } on FirebaseAuthException catch (e) {
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         SnackBar(content: Text(e.message ?? "Signup failed")),
// //       );
// //     }
// //   }
// // }

//   // Future<void> _signUp(BuildContext context) async {
//   //   if (_key.currentState!.validate()) {
//   //     try {
//   //       await FirebaseAuth.instance.createUserWithEmailAndPassword(
//   //         email: _email.text.trim(),
//   //         password: _password.text.trim(),
//   //       );

//   //       ScaffoldMessenger.of(context).showSnackBar(
//   //         const SnackBar(content: Text("Account created successfully")),
//   //       );

//   //       Navigator.pushReplacement(
//   //         context,
//   //         MaterialPageRoute(builder: (context) => LoginPage()),
//   //       );
//   //     } on FirebaseAuthException catch (e) {
//   //       ScaffoldMessenger.of(context).showSnackBar(
//   //         SnackBar(content: Text(e.message ?? "Signup failed")),
//   //       );
//   //     }
//   //   }
//   // }

//   @override
//   Widget build(BuildContext context) {
//     return SafeArea(
//       child: Scaffold(
//         backgroundColor: backgroundColor,
//         body: SingleChildScrollView(
//           padding: const EdgeInsets.all(25),
//           child: Form(
//             key: _key,
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 const SizedBox(height: 60),
//                 const Center(
//                   child: Text(
//                     "Sign Up",
//                     style: TextStyle(
//                         fontSize: 28,
//                         fontWeight: FontWeight.bold,
//                         color: Colors.white),
//                   ),
//                 ),
//                 const SizedBox(height: 40),
//                 const Text("Email",
//                     style:
//                         TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
//                 TextFormField(
//                   controller: _email,
//                   validator: (value) {
//                     if (value == null ||
//                         value.isEmpty ||
//                         !value.contains("@")) {
//                       return "Enter a valid email";
//                     }
//                     return null;
//                   },
//                   decoration: const InputDecoration(
//                     hintText: "Enter Email",
//                     border: UnderlineInputBorder(),
//                   ),
//                 ),
//                 const SizedBox(height: 20),
//                 const Text("Password",
//                     style:
//                         TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
//                 TextFormField(
//                   controller: _password,
//                   obscureText: true,
//                   validator: (value) {
//                     if (value == null || value.length < 6) {
//                       return "Minimum 6 characters required";
//                     }
//                     return null;
//                   },
//                   decoration: const InputDecoration(
//                     hintText: "Enter Password",
//                     border: UnderlineInputBorder(),
//                   ),
//                 ),
//                 const SizedBox(height: 20),
//                 const Text("Confirm Password",
//                     style:
//                         TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
//                 TextFormField(
//                   controller: _confirmPassword,
//                   obscureText: true,
//                   validator: (value) {
//                     if (value != _password.text) {
//                       return "Passwords do not match";
//                     }
//                     return null;
//                   },
//                   decoration: const InputDecoration(
//                     hintText: "Re-enter Password",
//                     border: UnderlineInputBorder(),
//                   ),
//                 ),
//                 const SizedBox(height: 40),
//                 ElevatedButton(
//                   onPressed: () => _signUp(context),
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.white,
//                     foregroundColor: backgroundColor,
//                     minimumSize: const Size(double.infinity, 50),
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(30),
//                     ),
//                   ),
//                   child: const Text("Sign Up",
//                       style: TextStyle(
//                           fontWeight: FontWeight.bold, fontSize: 18)),
//                 ),
//                 const SizedBox(height: 20),
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     const Text("Already have an account? "),
//                     GestureDetector(
//                       onTap: () {
//                         Navigator.pushReplacement(
//                           context,
//                           MaterialPageRoute(builder: (_) => LoginPage()),
//                         );
//                       },
//                       child: Text("Login",
//                           style: TextStyle(
//                               color: backgroundColor,
//                               fontWeight: FontWeight.bold)),
//                     ),
//                   // ],
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:firebase_core/firebase_core.dart';

// import 'package:firebasepractice/login.dart';
// import 'package:flutter/material.dart';

// class Signuppage extends StatelessWidget {
//   Signuppage({super.key});

//   final TextEditingController _email = TextEditingController();
//   final TextEditingController _password = TextEditingController();

//   final Color backgroundColor = const Color(0xFFF84561);
//   final GlobalKey<FormState> _key = GlobalKey<FormState>();

//   void SignUpPage(String Email,String Password)async{

//     final FirebaseAuth _auth=FirebaseAuth.instance;
//     try{
//      await _auth.createUserWithEmailAndPassword(email: Email, password:Password);
//     }
//     on FirebaseAuthException catch(Error)
//     {
//       print("Error:"+Error.toString());
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return SafeArea(
//       child: Scaffold(
//         backgroundColor: backgroundColor,
//         body: Column(
//           children: [
//             // Header / Logo
//             Padding(
//               padding: const EdgeInsets.only(top: 40),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: const [
//                   Text(
//                     "ImmoDr",
//                     style: TextStyle(
//                       fontWeight: FontWeight.bold,
//                       fontSize: 40,
//                       color: Colors.white,
//                     ),
//                   ),
//                   Icon(Icons.water_drop_outlined, size: 30, color: Colors.white),
//                   Text(
//                     "ps",
//                     style: TextStyle(
//                       fontWeight: FontWeight.bold,
//                       fontSize: 40,
//                       color: Colors.white,
//                     ),
//                   ),
//                 ],
//               ),
//             ),

//             const SizedBox(height: 20),

//             // White Container for form
//             Expanded(
//               child: Container(
//                 padding:
//                     const EdgeInsets.symmetric(horizontal: 25, vertical: 30),
//                 decoration: BoxDecoration(
//                   color: Colors.white,
//                   borderRadius: const BorderRadius.only(
//                     topLeft: Radius.circular(30),
//                     topRight: Radius.circular(30),
//                   ),
//                   boxShadow: [
//                     BoxShadow(
//                       offset: const Offset(0, -10),
//                       blurRadius: 20,
//                       color: Colors.black.withOpacity(0.2),
//                     )
//                   ],
//                 ),
//                 child: SingleChildScrollView(
//                   child: Form(
//                     key: _key,
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         const Text(
//                           "Sign Up",
//                           style: TextStyle(
//                               fontSize: 25, fontWeight: FontWeight.w600),
//                         ),
//                         const SizedBox(height: 30),

//                         // Email Field
//                         const Text(
//                           "Email",
//                           style: TextStyle(
//                               fontSize: 18, fontWeight: FontWeight.w500),
//                         ),
//                         TextFormField(
//                           controller: _email,
//                           validator: (value) {
//                             if (value == null || value.isEmpty) {
//                               return "Email is required";
//                             } else if (!value.contains("@") ||
//                                 !value.contains(".")) {
//                               return "Enter a valid email address";
//                             }
//                             return null;
//                           },
//                           decoration: InputDecoration(
//                             hintText: "Enter Email",
//                             enabledBorder: UnderlineInputBorder(
//                               borderSide: BorderSide(
//                                   color: Colors.grey.withOpacity(0.4)),
//                             ),
//                           ),
//                         ),
//                         const SizedBox(height: 20),

//                         // Password Field
//                         const Text(
//                           "Password",
//                           style: TextStyle(
//                               fontSize: 18, fontWeight: FontWeight.w500),
//                         ),
//                         TextFormField(
//                           controller: _password,
//                           obscureText: true,
//                           validator: (value) {
//                             if (value == null || value.isEmpty) {
//                               return "Password is required";
//                             } else if (value.length < 6) {
//                               return "Password must be at least 6 characters";
//                             }
//                             return null;
//                           },
//                           decoration: InputDecoration(
//                             hintText: "Enter Password",
//                             enabledBorder: UnderlineInputBorder(
//                               borderSide: BorderSide(
//                                   color: Colors.grey.withOpacity(0.4)),
//                             ),
//                           ),
//                         ),
//                         const SizedBox(height: 20),

//                         // Confirm Password Field
//                         const Text(
//                           "Confirm Password",
//                           style: TextStyle(
//                               fontSize: 18, fontWeight: FontWeight.w500),
//                         ),
//                         TextFormField(
//                           obscureText: true,
//                           validator: (value) {
//                             if (value != _password.text) {
//                               return "Passwords do not match";
//                             }
//                             return null;
//                           },
//                           decoration: InputDecoration(
//                             hintText: "Re-enter Password",
//                             enabledBorder: UnderlineInputBorder(
//                               borderSide: BorderSide(
//                                   color: Colors.grey.withOpacity(0.4)),
//                             ),
//                           ),
//                         ),

//                         const SizedBox(height: 30),

//                         // Sign Up Button
//                         GestureDetector(
//                           onTap: () {
//                             if (_key.currentState!.validate()) {
//                               // Navigate to login
//                               SignUpPage(_email.text,_password.text);
//                               Navigator.push(
//                                 context,
//                                 MaterialPageRoute(
//                                     builder: (context) => LoginPage()),
//                               );
//                             }
//                           },
//                           child: Center(
//                             child: Container(
//                               height: 50,
//                               width: double.infinity,
//                               decoration: BoxDecoration(
//                                 color: backgroundColor,
//                                 borderRadius: BorderRadius.circular(30),
//                               ),
//                               child: const Center(
//                                 child: Text(
//                                   "Sign Up",
//                                   style: TextStyle(
//                                     fontSize: 18,
//                                     fontWeight: FontWeight.bold,
//                                     color: Colors.white,
//                                   ),
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ),

//                         const SizedBox(height: 25),

//                         // Already have an account? Login
//                         Row(
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           children: [
//                             const Text(
//                               "Already have an account? ",
//                               style: TextStyle(
//                                   fontSize: 16, fontWeight: FontWeight.w500),
//                             ),
//                             GestureDetector(
//                               onTap: () {
//                                 Navigator.pop(context);
//                               },
//                               child: Text(
//                                 "Sign In",
//                                 style: TextStyle(
//                                   fontSize: 16,
//                                   fontWeight: FontWeight.bold,
//                                   color: backgroundColor,
//                                 ),
//                               ),
//                             ),
//                           ],
//                         ),

//                         const SizedBox(height: 25),

//                         // OR Divider
//                         Row(
//                           children: [
//                             Expanded(
//                               child: Divider(
//                                 color: Colors.grey.withOpacity(0.6),
//                                 thickness: 1,
//                               ),
//                             ),
//                             const Padding(
//                               padding: EdgeInsets.symmetric(horizontal: 10),
//                               child: Text(
//                                 "OR",
//                                 style:
//                                     TextStyle(color: Colors.grey, fontSize: 16),
//                               ),
//                             ),
//                             Expanded(
//                               child: Divider(
//                                 color: Colors.grey.withOpacity(0.6),
//                                 thickness: 1,
//                               ),
//                             ),
//                           ],
//                         ),

//                         const SizedBox(height: 25),

//                         // Social Icons
//                         Row(
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           children: [
//                             _socialIcon(Icons.facebook_outlined),
//                             const SizedBox(width: 15),
//                             _socialIcon(Icons.mail_outline),
//                             const SizedBox(width: 15),
//                             _socialIcon(Icons.call_outlined),
//                           ],
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   // Social Icon Widget
//   Widget _socialIcon(IconData icon) {
//     return ClipRRect(
//       borderRadius: BorderRadius.circular(8),
//       child: Container(
//         height: 50,
//         width: 50,
//         color: Colors.black,
//         child: Icon(icon, color: Colors.white, size: 28),
//       ),
//     );
//   }
// }
