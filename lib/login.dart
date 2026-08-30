import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebasepractice/admin/admin_panel.dart';
import 'package:firebasepractice/student/student_home_page.dart';
import 'package:flutter/material.dart';
import 'signUpPage.dart';

// ─── Design tokens ────────────────────────────────────────────
const _bg          = Color(0xFFF5F7FF);
const _surface     = Color(0xFFFFFFFF);
const _border      = Color(0xFFDDE3F0);
const _accent      = Color(0xFF1A6BFF);
const _textPrimary = Color(0xFF0F1923);
const _textMuted   = Color(0xFF6B7A99);
const _iconColor   = Color(0xFFADB8D0);

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _email    = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _obscurePassword = true;
  bool _isLoading       = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _email.text.trim(),
        password: _password.text.trim(),
      );
      final userEmail = _email.text.trim();
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => userEmail == "admin@college.edu"
                ? HomePage(email: userEmail)
                : StudentHomePage(email: userEmail),
          ),
        );
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.message ?? "Login failed"),
            backgroundColor: const Color(0xFFFFEEEE),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ─── Reusable field builder ───────────────────────────────────
  Widget _buildField({
    required String label,
    required TextEditingController controller,
    required IconData prefixIcon,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
    bool isPassword = false,
    String? Function(String?)? validator,
  }) {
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
          obscureText: isPassword && _obscurePassword,
          style: const TextStyle(color: _textPrimary, fontSize: 14),
          validator: validator,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: _iconColor, fontSize: 14),
            filled: true,
            fillColor: _surface,
            prefixIcon: Icon(prefixIcon, color: _iconColor, size: 20),
            suffixIcon: isPassword
                ? IconButton(
              icon: Icon(
                _obscurePassword
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                color: _iconColor,
                size: 20,
              ),
              onPressed: () =>
                  setState(() => _obscurePassword = !_obscurePassword),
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
              borderSide:
              const BorderSide(color: Color(0xFFE24B4A), width: 1.5),
            ),
            errorStyle:
            const TextStyle(color: Color(0xFFE24B4A), fontSize: 12),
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
                "Welcome back",
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w600,
                  color: _textPrimary,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                "Sign in to your account to continue",
                style: TextStyle(fontSize: 14, color: _textMuted),
              ),

              const SizedBox(height: 40),

              // ── Form ──
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    _buildField(
                      label: "Email address",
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
                      hint: "Your password",
                      isPassword: true,
                      validator: (v) {
                        if (v == null || v.isEmpty) return "Enter your password";
                        if (v.length < 6) return "Minimum 6 characters";
                        return null;
                      },
                    ),

                    // ── Forgot password ──
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () {},
                        style: TextButton.styleFrom(
                          foregroundColor: _accent,
                          padding: const EdgeInsets.only(top: 10),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text(
                          "Forgot password?",
                          style: TextStyle(fontSize: 13),
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // ── Sign in button ──
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _login,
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
                              "Sign in",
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
                    const Row(
                      children: [
                        Expanded(child: Divider(color: _border)),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16),
                          child: Text(
                            "or",
                            style: TextStyle(color: _iconColor, fontSize: 13),
                          ),
                        ),
                        Expanded(child: Divider(color: _border)),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // ── Sign up link ──
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          "Don't have an account?",
                          style: TextStyle(color: _textMuted, fontSize: 14),
                        ),
                        TextButton(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const Signuppage()),
                          ),
                          style: TextButton.styleFrom(
                            foregroundColor: _accent,
                            minimumSize: Size.zero,
                            padding: const EdgeInsets.only(left: 6),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: const Text(
                            "Create one",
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
// import 'package:flutter/material.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:firebasepractice/admin/admin_panel.dart';
// import 'package:firebasepractice/student/student_home_page.dart';
// import 'signUpPage.dart';
//
// class LoginPage extends StatefulWidget {
//   const LoginPage({super.key});
//
//   @override
//   State<LoginPage> createState() => _LoginPageState();
// }
//
// class _LoginPageState extends State<LoginPage> {
//   final TextEditingController _email = TextEditingController();
//   final TextEditingController _password = TextEditingController();
//   final _formKey = GlobalKey<FormState>();
//
//   bool _obscurePassword = true;
//   bool _isLoading = false;
//
//   // ─── Design tokens ───────────────────────────────────────────
//   // static const _bg          = Color(0xFF0F1923);
//   // static const _surface     = Color(0xFF182130);
//   // static const _border      = Color(0xFF1E2D42);
//   // static const _accent      = Color(0xFF1A6BFF);
//   // static const _textPrimary = Color(0xFFF0F4FF);
//   // static const _textMuted   = Color(0xFF6B7A99);
//   // static const _iconColor   = Color(0xFF3D5070);
//   static const _bg          = Color(0xFFF5F7FF);
//   static const _surface     = Color(0xFFFFFFFF);
//   static const _border      = Color(0xFFDDE3F0);
//   static const _textPrimary = Color(0xFF0F1923);
//   static const _textMuted   = Color(0xFF6B7A99);
//   static const _iconColor   = Color(0xFFADB8D0);
//
//
//   Future<void> _login() async {
//     if (!_formKey.currentState!.validate()) return;
//     setState(() => _isLoading = true);
//     try {
//       await FirebaseAuth.instance.signInWithEmailAndPassword(
//         email: _email.text.trim(),
//         password: _password.text.trim(),
//       );
//       final userEmail = _email.text.trim();
//       if (mounted) {
//         Navigator.pushReplacement(
//           context,
//           MaterialPageRoute(
//             builder: (_) => userEmail == "admin@college.edu"
//                 ? HomePage(email: userEmail)
//                 : StudentHomePage(email: userEmail),
//           ),
//         );
//       }
//     } on FirebaseAuthException catch (e) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text(e.message ?? "Login failed"),
//             backgroundColor: const Color(0xFF2A1A2E),
//             behavior: SnackBarBehavior.floating,
//             shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//           ),
//         );
//       }
//     } finally {
//       if (mounted) setState(() => _isLoading = false);
//     }
//   }
//
//   @override
//   void dispose() {
//     _email.dispose();
//     _password.dispose();
//     super.dispose();
//   }
//
//   // ─── Reusable field builder ───────────────────────────────────
//   Widget _buildField({
//     required String label,
//     required TextEditingController controller,
//     required IconData prefixIcon,
//     required String hint,
//     TextInputType keyboardType = TextInputType.text,
//     bool isPassword = false,
//     String? Function(String?)? validator,
//   }) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           label.toUpperCase(),
//           style: const TextStyle(
//             fontSize: 11,
//             fontWeight: FontWeight.w600,
//             color: _textMuted,
//             letterSpacing: 1.1,
//           ),
//         ),
//         const SizedBox(height: 8),
//         TextFormField(
//           controller: controller,
//           keyboardType: keyboardType,
//           obscureText: isPassword && _obscurePassword,
//           style: const TextStyle(color: _textPrimary, fontSize: 14),
//           validator: validator,
//           decoration: InputDecoration(
//             hintText: hint,
//             hintStyle: const TextStyle(color: _iconColor, fontSize: 14),
//             filled: true,
//             fillColor: _surface,
//             prefixIcon: Icon(prefixIcon, color: _iconColor, size: 20),
//             suffixIcon: isPassword
//                 ? IconButton(
//               icon: Icon(
//                 _obscurePassword
//                     ? Icons.visibility_outlined
//                     : Icons.visibility_off_outlined,
//                 color: _iconColor,
//                 size: 20,
//               ),
//               onPressed: () =>
//                   setState(() => _obscurePassword = !_obscurePassword),
//             )
//                 : null,
//             contentPadding:
//             const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
//             border: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: const BorderSide(color: _border),
//             ),
//             enabledBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: const BorderSide(color: _border),
//             ),
//             focusedBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: const BorderSide(color: _accent, width: 1.5),
//             ),
//             errorBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: const BorderSide(color: Color(0xFFE24B4A)),
//             ),
//             focusedErrorBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide:
//               const BorderSide(color: Color(0xFFE24B4A), width: 1.5),
//             ),
//             errorStyle: const TextStyle(color: Color(0xFFE24B4A), fontSize: 12),
//           ),
//         ),
//       ],
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: _bg,
//       body: SafeArea(
//         child: SingleChildScrollView(
//           padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 40),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               // ── Logo mark ──
//               Container(
//                 width: 48,
//                 height: 48,
//                 decoration: BoxDecoration(
//                   color: _accent,
//                   borderRadius: BorderRadius.circular(14),
//                 ),
//                 child: const Icon(Icons.school_outlined,
//                     color: Colors.white, size: 26),
//               ),
//
//               const SizedBox(height: 32),
//
//               // ── Heading ──
//               const Text(
//                 "Welcome back",
//                 style: TextStyle(
//                   fontSize: 26,
//                   fontWeight: FontWeight.w600,
//                   color: _textPrimary,
//                   letterSpacing: -0.3,
//                 ),
//               ),
//               const SizedBox(height: 6),
//               const Text(
//                 "Sign in to your account to continue",
//                 style: TextStyle(fontSize: 14, color: _textMuted),
//               ),
//
//               const SizedBox(height: 40),
//
//               // ── Form ──
//               Form(
//                 key: _formKey,
//                 child: Column(
//                   children: [
//                     _buildField(
//                       label: "Email address",
//                       controller: _email,
//                       prefixIcon: Icons.mail_outline_rounded,
//                       hint: "you@college.edu",
//                       keyboardType: TextInputType.emailAddress,
//                       validator: (v) {
//                         if (v == null || v.isEmpty) return "Enter your email";
//                         if (!v.contains('@')) return "Enter a valid email";
//                         return null;
//                       },
//                     ),
//
//                     const SizedBox(height: 20),
//
//                     _buildField(
//                       label: "Password",
//                       controller: _password,
//                       prefixIcon: Icons.lock_outline_rounded,
//                       hint: "Your password",
//                       isPassword: true,
//                       validator: (v) {
//                         if (v == null || v.isEmpty) return "Enter your password";
//                         if (v.length < 6) return "Minimum 6 characters";
//                         return null;
//                       },
//                     ),
//
//                     // Forgot password
//                     Align(
//                       alignment: Alignment.centerRight,
//                       child: TextButton(
//                         onPressed: () {},
//                         style: TextButton.styleFrom(
//                           foregroundColor: _accent,
//                           padding: const EdgeInsets.only(top: 10),
//                           minimumSize: Size.zero,
//                           tapTargetSize: MaterialTapTargetSize.shrinkWrap,
//                         ),
//                         child: const Text(
//                           "Forgot password?",
//                           style: TextStyle(fontSize: 13),
//                         ),
//                       ),
//                     ),
//
//                     const SizedBox(height: 24),
//
//                     // ── Sign in button ──
//                     SizedBox(
//                       width: double.infinity,
//                       height: 50,
//                       child: ElevatedButton(
//                         onPressed: _isLoading ? null : _login,
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: _accent,
//                           foregroundColor: Colors.white,
//                           disabledBackgroundColor:
//                           _accent.withOpacity(0.5),
//                           elevation: 0,
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(12),
//                           ),
//                         ),
//                         child: _isLoading
//                             ? const SizedBox(
//                           width: 20,
//                           height: 20,
//                           child: CircularProgressIndicator(
//                             color: Colors.white,
//                             strokeWidth: 2,
//                           ),
//                         )
//                             : const Row(
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           children: [
//                             Text(
//                               "Sign in",
//                               style: TextStyle(
//                                 fontSize: 15,
//                                 fontWeight: FontWeight.w600,
//                               ),
//                             ),
//                             SizedBox(width: 8),
//                             Icon(Icons.arrow_forward_rounded, size: 18),
//                           ],
//                         ),
//                       ),
//                     ),
//
//                     const SizedBox(height: 24),
//
//                     // ── Divider ──
//                     Row(
//                       children: [
//                         const Expanded(child: Divider(color: _border)),
//                         Padding(
//                           padding: const EdgeInsets.symmetric(horizontal: 16),
//                           child: Text(
//                             "or",
//                             style: TextStyle(color: _iconColor, fontSize: 13),
//                           ),
//                         ),
//                         const Expanded(child: Divider(color: _border)),
//                       ],
//                     ),
//
//                     const SizedBox(height: 24),
//
//                     // ── Sign up link ──
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         const Text(
//                           "Don't have an account?",
//                           style: TextStyle(color: _textMuted, fontSize: 14),
//                         ),
//                         TextButton(
//                           onPressed: () => Navigator.push(
//                             context,
//                             MaterialPageRoute(
//                                 builder: (_) => Signuppage()),
//                           ),
//                           style: TextButton.styleFrom(
//                             foregroundColor: _accent,
//                             minimumSize: Size.zero,
//                             padding: const EdgeInsets.only(left: 6),
//                             tapTargetSize: MaterialTapTargetSize.shrinkWrap,
//                           ),
//                           child: const Text(
//                             "Create one",
//                             style: TextStyle(
//                                 fontSize: 14, fontWeight: FontWeight.w600),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
// import 'package:flutter/material.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:firebasepractice/admin/admin_panel.dart';
// import 'package:firebasepractice/student/student_home_page.dart';
// import 'signUpPage.dart';
//
// class LoginPage extends StatelessWidget {
//   LoginPage({super.key});
//
//   final TextEditingController _email = TextEditingController();
//   final TextEditingController _password = TextEditingController();
//   final _formKey = GlobalKey<FormState>();
//   final Color backgroundColor = const Color(0xFFF84561);
//
//   Future<void> _login(BuildContext context) async {
//     if (_formKey.currentState!.validate()) {
//       try {
//         // ✅ Firebase Authentication
//         await FirebaseAuth.instance.signInWithEmailAndPassword(
//           email: _email.text.trim(),
//           password: _password.text.trim(),
//         );
//
//         final userEmail = _email.text.trim();
//
//         // ✅ Check if Admin or Student
//         if (context.mounted) {
//           if (userEmail == "admin@college.edu") {
//             Navigator.pushReplacement(
//               context,
//               MaterialPageRoute(builder: (_) => HomePage(email:userEmail)),
//             );
//           } else {
//             Navigator.pushReplacement(
//               context,
//               MaterialPageRoute(builder: (_) => StudentHomePage(email: userEmail)),
//             );
//           }
//         }
//       } on FirebaseAuthException catch (e) {
//         if (context.mounted) {
//           ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(content: Text(e.message ?? "Login failed")),
//           );
//         }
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
//           padding: const EdgeInsets.all(24.0),
//           child: Column(
//             children: [
//               const SizedBox(height: 60),
//               const Text(
//                 "Welcome Back 👋",
//                 style: TextStyle(
//                   fontSize: 28,
//                   fontWeight: FontWeight.bold,
//                   color: Colors.white,
//                 ),
//               ),
//               const SizedBox(height: 10),
//               const Text(
//                 "Login to your account",
//                 style: TextStyle(color: Colors.white70, fontSize: 16),
//               ),
//               const SizedBox(height: 50),
//
//               // 🔹 Login Form
//               Form(
//                 key: _formKey,
//                 child: Column(
//                   children: [
//                     TextFormField(
//                       controller: _email,
//                       keyboardType: TextInputType.emailAddress,
//                       decoration: InputDecoration(
//                         labelText: 'Email',
//                         prefixIcon: const Icon(Icons.email_outlined),
//                         filled: true,
//                         fillColor: Colors.white,
//                         border: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                       ),
//                       validator: (value) {
//                         if (value == null || value.isEmpty) {
//                           return 'Enter your email';
//                         }
//                         return null;
//                       },
//                     ),
//                     const SizedBox(height: 20),
//                     TextFormField(
//                       controller: _password,
//                       obscureText: true,
//                       decoration: InputDecoration(
//                         labelText: 'Password',
//                         prefixIcon: const Icon(Icons.lock_outline),
//                         filled: true,
//                         fillColor: Colors.white,
//                         border: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                       ),
//                       validator: (value) {
//                         if (value == null || value.isEmpty) {
//                           return 'Enter your password';
//                         }
//                         return null;
//                       },
//                     ),
//                     const SizedBox(height: 30),
//                     ElevatedButton(
//                       onPressed: () => _login(context),
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: Colors.white,
//                         foregroundColor: backgroundColor,
//                         padding: const EdgeInsets.symmetric(
//                             horizontal: 100, vertical: 14),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(30),
//                         ),
//                       ),
//                       child: const Text(
//                         "Login",
//                         style: TextStyle(fontSize: 18),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//
//               const SizedBox(height: 20),
//               TextButton(
//                 onPressed: () {
//                   Navigator.push(
//                     context,
//                     MaterialPageRoute(builder: (context) => Signuppage()),
//                   );
//                 },
//                 child: const Text(
//                   "Don't have an account? Sign Up",
//                   style: TextStyle(color: Colors.white),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

// import 'package:firebasepractice/admin/admin_panel.dart';
// import 'package:flutter/material.dart';
// import 'package:firebase_auth/firebase_auth.dart';

// import 'signUpPage.dart';

// class LoginPage extends StatelessWidget {
//   LoginPage({super.key});

//   final TextEditingController _email = TextEditingController();
//   final TextEditingController _password = TextEditingController();
//   final _formKey = GlobalKey<FormState>();
//   final Color backgroundColor = const Color(0xFFF84561);

//   Future<void> _login(BuildContext context) async {
//     if (_formKey.currentState!.validate()) {
//       try {
//         // ✅ Sign in using Firebase Authentication
//         await FirebaseAuth.instance.signInWithEmailAndPassword(
//           email: _email.text.trim(),
//           password: _password.text.trim(),
//         );

//         final userEmail = _email.text.trim();

//         // ✅ Navigate to same HomePage for both Admin & Students
//         if (context.mounted) {
//           Navigator.pushReplacement(
//             context,
//             MaterialPageRoute(
//               builder: (context) => HomePage(email: userEmail),
//             ),
//           );
//         }
//       } on FirebaseAuthException catch (e) {
//         if (context.mounted) {
//           ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(content: Text(e.message ?? "Login failed")),
//           );
//         }
//       }
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return SafeArea(
//       child: Scaffold(
//         backgroundColor: backgroundColor,
//         body: SingleChildScrollView(
//           padding: const EdgeInsets.all(24.0),
//           child: Column(
//             children: [
//               const SizedBox(height: 60),
//               const Text(
//                 "Welcome Back 👋",
//                 style: TextStyle(
//                   fontSize: 28,
//                   fontWeight: FontWeight.bold,
//                   color: Colors.white,
//                 ),
//               ),
//               const SizedBox(height: 10),
//               const Text(
//                 "Login to your account",
//                 style: TextStyle(color: Colors.white70, fontSize: 16),
//               ),
//               const SizedBox(height: 50),

//               // 🔹 Login Form
//               Form(
//                 key: _formKey,
//                 child: Column(
//                   children: [
//                     TextFormField(
//                       controller: _email,
//                       keyboardType: TextInputType.emailAddress,
//                       decoration: InputDecoration(
//                         labelText: 'Email',
//                         prefixIcon: const Icon(Icons.email_outlined),
//                         filled: true,
//                         fillColor: Colors.white,
//                         border: OutlineInputBorder(
//                           // borderRadius: BorderRadius.circular(12),
//                         ),
//                       ),
//                       validator: (value) {
//                         if (value == null || value.isEmpty) {
//                           return 'Enter your email';
//                         }
//                         return null;
//                       },
//                     ),
//                     const SizedBox(height: 20),
//                     TextFormField(
//                       controller: _password,
//                       obscureText: true,
//                       decoration: InputDecoration(
//                         labelText: 'Password',
//                         prefixIcon: const Icon(Icons.lock_outline),
//                         filled: true,
//                         fillColor: Colors.white,
//                         border: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                       ),
//                       validator: (value) {
//                         if (value == null || value.isEmpty) {
//                           return 'Enter your password';
//                         }
//                         return null;
//                       },
//                     ),
//                     const SizedBox(height: 30),
//                     ElevatedButton(
//                       onPressed: () => _login(context),
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: Colors.white,
//                         foregroundColor: backgroundColor,
//                         padding: const EdgeInsets.symmetric(
//                             horizontal: 100, vertical: 14),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(30),
//                         ),
//                       ),
//                       child: const Text(
//                         "Login",
//                         style: TextStyle(fontSize: 18),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),

//               const SizedBox(height: 20),
//               TextButton(
//                 onPressed: () {
//                   Navigator.push(
//                     context,
//                     MaterialPageRoute(builder: (context) => Signuppage()),
//                   );
//                 },
//                 child: const Text(
//                   "Don't have an account? Sign Up",
//                   style: TextStyle(color: Colors.white),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }


// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:firebasepractice/homepage.dart';
// import 'package:firebasepractice/signUpPage.dart';
// import 'package:flutter/material.dart';

// class LoginPage extends StatelessWidget {
//   LoginPage({super.key});

  
//   void SignInPage(String Email,String Password)async{

//     final FirebaseAuth _auth=FirebaseAuth.instance;
//     try{
//      await _auth.signInWithEmailAndPassword(email: Email, password: Password);
//     }
//     on FirebaseAuthException catch(Error)
//     {
//       print("Error:"+Error.toString());
//     }
//   }
//   final Color backgroundColor = const Color.fromRGBO(248, 69, 97, 1);
//   final GlobalKey <FormState> _key= GlobalKey <FormState>();

//   void moveToHome(BuildContext context){
//     if(_key.currentState!.validate()){
//       SignInPage(_email.text, _password.text);
//         Navigator.push(
//                             context,
//                             MaterialPageRoute(
//                                 builder: (context) => Homepage()),
//                           );
//     };
//   }

//   TextEditingController _email=TextEditingController();
//   TextEditingController _password=TextEditingController();

//   @override
//   Widget build(BuildContext context) {
//     return SafeArea(
//       child: Scaffold(
//         backgroundColor: backgroundColor,
//         body: Column(
//           children: [
//             // Logo Row
//             Padding(
//               padding: const EdgeInsets.only(top: 40),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: const [
//                   Text(
//                     "ImmoDr",
//                     style: TextStyle(
//                         fontWeight: FontWeight.bold,
//                         fontSize: 40,
//                         color: Colors.white),
//                   ),
//                   Icon(Icons.water_drop_outlined,
//                       size: 30, color: Colors.white),
//                   Text(
//                     "ps",
//                     style: TextStyle(
//                         fontWeight: FontWeight.bold,
//                         fontSize: 40,
//                         color: Colors.white),
//                   ),
//                 ],
//               ),
//             ),

//             const SizedBox(height: 20),

//             // White Sign-in Container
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
//                   child: Column( 
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       const Text(
//                         "Sign In",
//                         style: TextStyle(
//                             fontSize: 25, fontWeight: FontWeight.w600),
//                       ),
//                       const SizedBox(height: 20),

//                       // Email Field
//                     Form(
//                       key: _key,
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start  ,
//                         children: [
//                           const Text(
//                           "Email",
//                           style: TextStyle(
//                               fontSize: 18, fontWeight: FontWeight.w500),
//                         ),
//                         TextFormField(
//                           controller: _email,
//                           validator:(value){
//                             if(value!.isEmpty){
//                               return "PLease enter email";
//                             }else if(value.contains("@gmail.com")){//!if not contain
//                               return  "Please enter Valid Email";
//                               }
//                             return null;
//                           } ,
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
//                           validator: (value){
//                             if (value!.isEmpty){
//                               return "Please enter Password";
//                             }
//                             else{
//                               return "Length should be greater then 6";
//                             }
//                             return null;
//                           },
//                           obscureText: true,
//                           decoration: InputDecoration(
//                             hintText: "Enter Password",
//                             enabledBorder: UnderlineInputBorder(
//                               borderSide: BorderSide(
//                                   color: Colors.grey.withOpacity(0.4)),
//                             ),
//                           ),
//                         ),
//                       ],),
//                     ),

//                       const SizedBox(height: 15),

//                       // Forget Password
//                       Align(
//                         alignment: Alignment.centerRight,
//                         child: Text(
//                           "Forget Password?",
//                           style: TextStyle(
//                             fontSize: 14,
//                             fontWeight: FontWeight.w500,
//                             color: Colors.grey[800],
//                           ),
//                         ),
//                       ),
//                       const SizedBox(height: 25),

//                       // Sign In Button
//                       GestureDetector(
//                         onTap: () {
//                           // Temporary navigation (you can replace with login logic)
//                         moveToHome(context);
//                         },
//                         child: Center(
//                           child: Container(
//                             height: 50,
//                             width: double.infinity,
//                             decoration: BoxDecoration(
//                               color: backgroundColor,
//                               borderRadius: BorderRadius.circular(30),
//                             ),
//                             child: const Center(
//                               child: Text(
//                                 "Sign In",
//                                 style: TextStyle(
//                                     fontSize: 18,
//                                     fontWeight: FontWeight.bold,
//                                     color: Colors.white),
//                               ),
//                             ),
//                           ),
//                         ),
//                       ),

//                       const SizedBox(height: 25),

//                       // Sign Up Row (with InkWell)
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           const Text(
//                             "Don't have an account? ",
//                             style: TextStyle(
//                                 fontSize: 16, fontWeight: FontWeight.w500),
//                           ),
//                           InkWell(
//                             onTap: () {
//                               Navigator.push(
//                                 context,
//                                 MaterialPageRoute(
//                                     builder: (context) => Signuppage()),
//                               );
//                             },
//                             child: Text(
//                               "Sign Up",
//                               style: TextStyle(
//                                   fontSize: 16,
//                                   fontWeight: FontWeight.bold,
//                                   color: backgroundColor),
//                             ),
//                           ),
//                         ],
//                       ),

//                       const SizedBox(height: 20),

//                       // OR Divider
//                       Row(
//                         children: [
//                           Expanded(
//                             child: Divider(
//                               color: Colors.grey.withOpacity(0.6),
//                               thickness: 1,
//                             ),
//                           ),
//                           const Padding(
//                             padding: EdgeInsets.symmetric(horizontal: 10),
//                             child: Text("OR",
//                                 style: TextStyle(
//                                     color: Colors.grey, fontSize: 16)),
//                           ),
//                           Expanded(
//                             child: Divider(
//                               color: Colors.grey.withOpacity(0.6),
//                               thickness: 1,
//                             ),
//                           ),
//                         ],
//                       ),

//                       const SizedBox(height: 25),

//                       // Social Icons
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           _socialIcon(Icons.facebook_outlined),
//                           const SizedBox(width: 15),
//                           _socialIcon(Icons.mail_outline),
//                           const SizedBox(width: 15),
//                           _socialIcon(Icons.call_outlined),
//                         ],
//                       )
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   // Widget for social icons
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
