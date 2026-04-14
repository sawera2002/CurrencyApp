import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ResetPassword extends StatefulWidget {
  const ResetPassword({super.key});

  @override
  State<ResetPassword> createState() => _ResetPasswordState();
}

class _ResetPasswordState extends State<ResetPassword> {
  final _auth = FirebaseAuth.instance;
  final _email = TextEditingController();

  Future<void> _resetPassword() async {
    try {
      await _auth.sendPasswordResetEmail(email: _email.text.trim());
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Password reset email sent!")));
      Navigator.pop(context);
    } on FirebaseAuthException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message ?? "Error sending reset email")));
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
                Icon(Icons.lock_reset_rounded, size: 80, color: accentColor),
                const SizedBox(height: 12),
                Text("Reset Password", style: TextStyle(color: textColor, fontSize: 28, fontWeight: FontWeight.bold, letterSpacing: 1.1)),
                const SizedBox(height: 30),

                TextField(
                  controller: _email,
                  style: TextStyle(color: textColor),
                  cursorColor: accentColor,
                  decoration: InputDecoration(
                    labelText: 'Enter your Email',
                    labelStyle: const TextStyle(color: Colors.white60),
                    prefixIcon: Icon(Icons.email_outlined, color: accentColor),
                    filled: true,
                    fillColor: inputFillColor,
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: inputBorderColor)),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: accentColor)),
                  ),
                ),
                const SizedBox(height: 28),

                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: _resetPassword,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    child: Ink(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [accentColor, Colors.tealAccent]),
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [BoxShadow(color: accentColor.withOpacity(0.4), blurRadius: 12, offset: const Offset(0, 4))]
                      ),
                      child: Container(
                        alignment: Alignment.center,
                        child: const Text("SEND RESET LINK", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16)),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: const Text("Back to Login", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}