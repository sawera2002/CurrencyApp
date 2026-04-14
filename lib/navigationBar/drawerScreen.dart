import 'package:app_currensee/setting/pdfScreen.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:url_launcher/url_launcher.dart';

class DrawerScreen extends StatefulWidget {
  const DrawerScreen({super.key});

  @override
  State<DrawerScreen> createState() => _DrawerScreenState();
}

class _DrawerScreenState extends State<DrawerScreen> {
  User? _currentUser;

  @override
  void initState() {
    super.initState();
    _currentUser = FirebaseAuth.instance.currentUser;
  }

  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();
    Navigator.pushReplacementNamed(context, '/login');
  }

  @override
  Widget build(BuildContext context) {
    // --- THEME COLORS ---
    final gradientStartColor = const Color(0xFF021619);
    final gradientEndColor = const Color(0xFF05282C);
    final accentColor = const Color(0xFF14F1D9); // Neon Cyan
    final textColor = Colors.white;
    final subtitleColor = const Color(0xFF8E9BAE);

    // --- NAME LOGIC FIX ---
    // Agar displayName null ya empty hai, to 'Guest' use karein
    String displayName = _currentUser?.displayName ?? 'Guest';
    if (displayName.trim().isEmpty) {
      displayName = 'Guest';
    }
    String firstLetter = displayName[0].toUpperCase();

    return Drawer(
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [gradientStartColor, gradientEndColor],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: ListView(
          children: [
            // === USER PROFILE HEADER ===
            UserAccountsDrawerHeader(
              accountName: Text(
                displayName,
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: textColor),
              ),
              accountEmail: Text(
                _currentUser?.email ?? 'Please log in',
                style: TextStyle(fontSize: 14, color: subtitleColor),
              ),
              currentAccountPicture: CircleAvatar(
                backgroundColor: accentColor.withOpacity(0.2),
                child: Text(
                  firstLetter, // Fixed Logic Here
                  style: TextStyle(fontSize: 24, color: accentColor, fontWeight: FontWeight.bold),
                ),
              ),
              decoration: BoxDecoration(
                color: Colors.transparent, 
                border: Border(bottom: BorderSide(color: accentColor.withOpacity(0.2)))
              ),
            ),
            
            // === MAIN NAVIGATION ===
            _buildDrawerItem(Icons.home, "Home", '/bottomBar', accentColor, textColor),
            _buildDrawerItem(Icons.list, "Currency List", '/list', accentColor, textColor),
            _buildDrawerItem(Icons.history, "History", '/history', accentColor, textColor),
            _buildDrawerItem(Icons.notifications_active, "Notification", '/notification', accentColor, textColor),
           
            Divider(color: accentColor.withOpacity(0.2), indent: 16, endIndent: 16),

            // === HELP & LEARNING SECTION ===
            Padding(
              padding: const EdgeInsets.only(left: 16.0, top: 10.0, bottom: 10.0),
              child: Text("Help & Learning", style: TextStyle(color: subtitleColor, fontSize: 12, letterSpacing: 1)),
            ),
       
            _buildDrawerItem(Icons.help_outline, "Help & Support", '/help&support', accentColor, textColor),
            _buildDrawerItem(Icons.feedback_outlined, "Send Feedback", '/feedback', accentColor, textColor),

            Divider(color: accentColor.withOpacity(0.2), indent: 16, endIndent: 16),
            
            // === LOGIN / LOGOUT ===
            _currentUser != null
                ? ListTile(
                    leading: Icon(Icons.logout, color: Colors.redAccent),
                    title: Text("Logout", style: TextStyle(color: textColor)),
                    onTap: _logout,
                  )
                : _buildDrawerItem(Icons.login, "Login", '/login', accentColor, textColor),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerItem(IconData icon, String title, String route, Color iconColor, Color textColor) {
    return ListTile(
      leading: Icon(icon, color: iconColor),
      title: Text(title, style: TextStyle(color: textColor)),
      onTap: () {
        if(route == '/login') {
           Navigator.pushReplacementNamed(context, route);
        } else {
           Navigator.pushNamed(context, route);
        }
      },
    );
  }
}