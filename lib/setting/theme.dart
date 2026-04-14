import 'package:flutter/material.dart';

class ThemeScreen extends StatefulWidget {
  const ThemeScreen({Key? key}) : super(key: key);

  @override
  State<ThemeScreen> createState() => _ThemeScreenState();
}

class _ThemeScreenState extends State<ThemeScreen> {
  String _selectedTheme = 'System'; // Default

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("App Theme"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
      ),
      body: Column(
        children: [
          RadioListTile<String>(
            title: const Text("System Default"),
            value: "System",
            groupValue: _selectedTheme,
            onChanged: (value) => setState(() => _selectedTheme = value!),
          ),
          RadioListTile<String>(
            title: const Text("Light Mode"),
            value: "Light",
            groupValue: _selectedTheme,
            onChanged: (value) => setState(() => _selectedTheme = value!),
          ),
          RadioListTile<String>(
            title: const Text("Dark Mode"),
            value: "Dark",
            groupValue: _selectedTheme,
            onChanged: (value) => setState(() => _selectedTheme = value!),
          ),
        ],
      ),
    );
  }
}