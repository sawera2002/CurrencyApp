import 'package:app_currensee/navigationBar/drawerScreen.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // --- THEME COLORS ---
  final gradientStartColor = const Color(0xFF021619);
  final gradientEndColor = const Color(0xFF05282C);
  final accentColor = const Color(0xFF14F1D9); // Neon Cyan
  final textColor = Colors.white;
  final subtitleColor = const Color(0xFF8E9BAE);
  final cardColor = const Color(0xFF09363B).withOpacity(0.5);

  Future<void> _showDeleteConfirmation(BuildContext context) async {
    TextEditingController passwordController = TextEditingController();

    return showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF03191C), // Dark Dialog
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(color: Colors.white10)),
          title: const Text("Delete Account", style: TextStyle(color: Colors.white)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "This action cannot be undone. Enter password to confirm.",
                style: TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: passwordController,
                obscureText: true,
                style: const TextStyle(color: Colors.white),
                cursorColor: accentColor,
                decoration: InputDecoration(
                  labelText: "Password",
                  labelStyle: TextStyle(color: subtitleColor),
                  filled: true,
                  fillColor: Colors.black26,
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.white10)),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: accentColor)),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("Cancel", style: TextStyle(color: subtitleColor)),
            ),
            ElevatedButton(
              onPressed: () async {
                await _deleteAccount(context, passwordController.text);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text("Delete", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  Future<void> _deleteAccount(BuildContext context, String password) async {
    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        AuthCredential credential = EmailAuthProvider.credential(
          email: user.email!,
          password: password,
        );
        await user.reauthenticateWithCredential(credential);
        await FirebaseFirestore.instance.collection('users').doc(user.uid).delete();
        await user.delete();
        Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
      }
    } catch (e) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Failed: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text("Settings", style: TextStyle(color: textColor, fontWeight: FontWeight.bold, letterSpacing: 1)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: accentColor),
      ),
      drawer: DrawerScreen(),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [gradientStartColor, gradientEndColor],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: ListView(
          padding: const EdgeInsets.only(top: 100),
          children: [
            // Account Section
            _buildSectionTitle('Account'),
            _buildSettingsTile(Icons.lock_outline, "Change Password", () => Navigator.pushNamed(context, '/changepassword')),
            _buildSettingsTile(Icons.delete_outline, "Delete Account", () => _showDeleteConfirmation(context), isDestructive: true),

            const SizedBox(height: 20),

            // Help & Support Section
            _buildSectionTitle('Support'),
            _buildSettingsTile(Icons.menu_book_outlined, "User Guide", () => Navigator.pushNamed(context, '/pdf')),
            // _buildSettingsTile(Icons.video_collection_outlined, "Video Tutorial", () => Navigator.pushNamed(context, '/video')),

            const SizedBox(height: 20),

            // About Section
            _buildSectionTitle('Legal'),
            _buildSettingsTile(Icons.privacy_tip_outlined, "Privacy Policy", () => Navigator.pushNamed(context, '/privacy&policy')),
            _buildSettingsTile(Icons.description_outlined, "Terms & Conditions", () => Navigator.pushNamed(context, '/terms&condition')),

            const SizedBox(height: 40),

            // App Version
            Center(
              child: Text(
                'v1.0.0',
                style: TextStyle(color: Colors.white24, fontSize: 12, letterSpacing: 2),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 10, 24, 10),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(color: accentColor, fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 1.5),
      ),
    );
  }

  Widget _buildSettingsTile(IconData icon, String title, VoidCallback onTap, {bool isDestructive = false}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: isDestructive ? Colors.redAccent.withOpacity(0.1) : Colors.white10,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: isDestructive ? Colors.redAccent : accentColor, size: 20),
        ),
        title: Text(title, style: TextStyle(color: isDestructive ? Colors.redAccent : textColor, fontWeight: FontWeight.w500)),
        trailing: Icon(Icons.arrow_forward_ios, size: 14, color: Colors.white24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        onTap: onTap,
      ),
    );
  }
}