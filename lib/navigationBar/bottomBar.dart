import 'package:app_currensee/currencyConverter/converterScreen.dart';
import 'package:app_currensee/currencyConverter/currencyList.dart';
import 'package:app_currensee/currencyConverter/historyScreen.dart';
import 'package:app_currensee/dashboard.dart';
import 'package:app_currensee/rateAlerts/news.dart';
import 'package:app_currensee/rateAlerts/alert.dart';
import 'package:app_currensee/rateAlerts/exchangeRate.dart';
import 'package:app_currensee/setting/settingScreen.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class BottomnavigationScreen extends StatefulWidget {
  const BottomnavigationScreen({super.key});

  @override
  State<BottomnavigationScreen> createState() => _BottomnavigationScreenState();
}

class _BottomnavigationScreenState extends State<BottomnavigationScreen> {
  int _selectedIndex = 0;
  
  final List<Widget> _screens = [
    HomeScreen(),
    ConverterScreen(),
    exchangeScreen(targetCurrency: 'PKR'),
    CurrencyNewsScreen(),
    alertScreen(),
    SettingsScreen()
  ];

   void _onItemTapped(int index) {
    // Logic for restricted tabs
    if (index == 3 || index == 4) { // Assuming Alerts and Settings need auth
      User? user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        setState(() => _selectedIndex = index);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please login first to access this feature.'),
            backgroundColor: Color(0xFF09363B), // Dark Teal SnackBar
          ),
        );
      }
    } else {
      setState(() => _selectedIndex = index);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Theme Colors
    final navBgColor = const Color(0xFF021619); // Very Dark Teal
    final selectedColor = const Color(0xFF14F1D9); // Neon Cyan
    final unselectedColor = const Color(0xFF8E9BAE); // Cool Grey

    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: Theme(
        data: Theme.of(context).copyWith(
          canvasColor: navBgColor, // Sets background for the nav bar
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: _onItemTapped,
          backgroundColor: navBgColor, 
          selectedItemColor: selectedColor,
          unselectedItemColor: unselectedColor,
          showUnselectedLabels: true,
          type: BottomNavigationBarType.fixed, // Keeps all items visible
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
          unselectedLabelStyle: const TextStyle(fontSize: 10),
          elevation: 10,
          
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.dashboard_outlined), activeIcon: Icon(Icons.dashboard), label: "Home"),
            BottomNavigationBarItem(icon: Icon(Icons.currency_exchange), label: "Convert"),
            BottomNavigationBarItem(icon: Icon(Icons.show_chart), label: "Rates"),
            BottomNavigationBarItem(icon: Icon(Icons.newspaper), label: "News"), 
            BottomNavigationBarItem(icon: Icon(Icons.notifications_none), activeIcon: Icon(Icons.notifications), label: "Alerts"),
            BottomNavigationBarItem(icon: Icon(Icons.settings_outlined), activeIcon: Icon(Icons.settings), label: "Setting"), 
          ],
        ),
      ),
    );
  }
}