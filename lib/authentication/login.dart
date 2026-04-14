import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _auth = FirebaseAuth.instance;
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _hidePass = true;

 Future<void> _loginWithGoogle() async {
    try {
      final GoogleSignIn googleSignIn = GoogleSignIn(
         clientId: '306262270719-c07em4i4mj8um42d9ku0jghi3vcmsc3o.apps.googleusercontent.com', // Windows/Web ke liye ye zaroori hai
      );

      // 1. Sign In Trigger
      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();

      if (googleUser == null) return; // User cancelled

      // 2. Authentication Details
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      // 3. Credential Create (Web par accessToken null ho sakta hai, isliye check lagaya)
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken, 
        idToken: googleAuth.idToken,
      );

      // 4. Firebase Sign In
      await _auth.signInWithCredential(credential);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Google Login Successful")));
        Navigator.pushReplacementNamed(context, '/bottomBar');
      }
    } catch (e) {
      print("Error: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Login Error: $e")));
      }
    }
  }
  // --- Google Login Logic End ---

  Future<void> _login() async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: _email.text.trim(),
        password: _password.text.trim(),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Login Successful")));
        Navigator.pushReplacementNamed(context, '/bottomBar');
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message ?? "Login Failed")));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final gradientStartColor = const Color(0xFF021619);
    final gradientEndColor = const Color(0xFF05282C);
    final accentColor = const Color(0xFF14F1D9);
    final textColor = Colors.white;
    final inputFillColor = const Color(0xFF09363B).withOpacity(0.5);
    final inputBorderColor = const Color(0xFF14F1D9).withOpacity(0.3);

    return Scaffold(
      body: Container(
        height: double.infinity, // Full height ensure karein
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [gradientStartColor, gradientEndColor],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.05),
                      shape: BoxShape.circle,
                      border: Border.all(color: accentColor.withOpacity(0.5))),
                  child: Icon(Icons.login_rounded, size: 50, color: accentColor),
                ),
                const SizedBox(height: 20),
                Text("Welcome Back",
                    style: TextStyle(
                        color: textColor,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.1)),
                const SizedBox(height: 5),
                Text("Sign in to continue",
                    style: TextStyle(color: Colors.white54, fontSize: 14)),
                const SizedBox(height: 40),

                TextField(
                  controller: _email,
                  style: TextStyle(color: textColor),
                  cursorColor: accentColor,
                  decoration: InputDecoration(
                    labelText: 'Email Address',
                    labelStyle: const TextStyle(color: Colors.white60),
                    prefixIcon: Icon(Icons.email_outlined, color: accentColor),
                    filled: true,
                    fillColor: inputFillColor,
                    enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(color: inputBorderColor)),
                    focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(color: accentColor)),
                  ),
                ),
                const SizedBox(height: 18),

                TextField(
                  controller: _password,
                  obscureText: _hidePass,
                  style: TextStyle(color: textColor),
                  cursorColor: accentColor,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    labelStyle: const TextStyle(color: Colors.white60),
                    prefixIcon: Icon(Icons.lock_outline, color: accentColor),
                    suffixIcon: IconButton(
                      icon: Icon(
                          _hidePass ? Icons.visibility_off : Icons.visibility,
                          color: Colors.white54),
                      onPressed: () => setState(() => _hidePass = !_hidePass),
                    ),
                    filled: true,
                    fillColor: inputFillColor,
                    enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(color: inputBorderColor)),
                    focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(color: accentColor)),
                  ),
                ),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerRight,
                  child: GestureDetector(
                    onTap: () => Navigator.pushReplacementNamed(context, '/forgetPassword'),
                    child: Text("Forgot Password?",
                        style: TextStyle(
                            color: accentColor, fontWeight: FontWeight.w500)),
                  ),
                ),
                const SizedBox(height: 30),

                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: _login,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                    child: Ink(
                      decoration: BoxDecoration(
                          gradient: LinearGradient(
                              colors: [accentColor, Colors.tealAccent]),
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [
                            BoxShadow(
                                color: accentColor.withOpacity(0.4),
                                blurRadius: 12,
                                offset: const Offset(0, 4))
                          ]),
                      child: Container(
                        alignment: Alignment.center,
                        child: const Text("LOGIN",
                            style: TextStyle(
                                color: Colors.black,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                letterSpacing: 1)),
                      ),
                    ),
                  ),
                ),

                // --- OR DIVIDER Start ---
                const SizedBox(height: 25),
                Row(
                  children: [
                    Expanded(child: Divider(color: Colors.white24)),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Text("OR", style: TextStyle(color: Colors.white54)),
                    ),
                    Expanded(child: Divider(color: Colors.white24)),
                  ],
                ),
                const SizedBox(height: 25),
                // --- OR DIVIDER End ---

                // --- GOOGLE BUTTON Start ---
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: OutlinedButton.icon(
                    onPressed: _loginWithGoogle,
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: Colors.white30),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      backgroundColor: Colors.white.withOpacity(0.05),
                    ),
                    // Google Icon ke liye aap 'font_awesome_flutter' use kar sakti hain
                    // ya asset image. Filhal main standard Icon use kar raha hoon.
                    icon: Image.network(
                      'https://upload.wikimedia.org/wikipedia/commons/thumb/c/c1/Google_%22G%22_logo.svg/1200px-Google_%22G%22_logo.svg.png',
                      height: 24,
                    ),
                    label: Text(
                      "Sign in with Google",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
                // --- GOOGLE BUTTON End ---

                const SizedBox(height: 30),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text("Don't have an account? ",
                        style: TextStyle(color: Colors.white60)),
                    GestureDetector(
                      onTap: () =>
                          Navigator.pushReplacementNamed(context, '/register'),
                      child: Text("Register",
                          style: TextStyle(
                              color: accentColor, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}