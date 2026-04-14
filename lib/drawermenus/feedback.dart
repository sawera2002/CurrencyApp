import 'dart:convert';
import 'dart:io';
import 'package:app_currensee/navigationBar/drawerScreen.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';

class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key});

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  final _emailController = TextEditingController();
  final _subjectController = TextEditingController();
  final _descriptionController = TextEditingController();

  final List<String> _type = [
    'General Feedback',
    'Bug report',
    'Feature Request',
    'Other'
  ];
  String? _feedbackType;
  String? _base64Image;

  Future<void> _addFeedback() async {
    final email = _emailController.text.trim();
    final subject = _subjectController.text.trim();
    final des = _descriptionController.text.trim();

    if (email.isEmpty ||
        subject.isEmpty ||
        des.isEmpty ||
        _feedbackType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all fields...")),
      );
      return;
    }

    try {
      await FirebaseFirestore.instance.collection('feedback').add({
        'email': email,
        'feedbackType': _feedbackType,
        'subject': subject,
        'description': des,
        'image': _base64Image,
        'createdAt': Timestamp.now()
      });
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Issue Reported ✅')));
      _emailController.clear();
      _descriptionController.clear();
      _subjectController.clear();
      setState(() {
        _feedbackType = null;
        _base64Image = null;
      });
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("ERROR : $e")));
    }
  }

  Future<void> _pickimg() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);

    if (image != null) {
      final imageBytes = await File(image.path).readAsBytes();
      final base64String = base64Encode(imageBytes);
      setState(() {
        _base64Image = base64String;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // --- THEME COLORS ---
    final gradientStartColor = const Color(0xFF021619);
    final gradientEndColor = const Color(0xFF05282C);
    final accentColor = const Color(0xFF14F1D9); // Neon Cyan
    final textColor = Colors.white;
    final subtitleColor = const Color(0xFF8E9BAE);
    
    // Glassmorphism Styles
    final inputFillColor = const Color(0xFF09363B).withOpacity(0.5);
    final inputBorderColor = const Color(0xFF14F1D9).withOpacity(0.3);

    InputDecoration inputDecoration(String label, {IconData? icon}) {
      return InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: subtitleColor),
        filled: true,
        fillColor: inputFillColor,
        prefixIcon: icon != null ? Icon(icon, color: accentColor) : null,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: inputBorderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: accentColor),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      );
    }

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text("Feedback", style: TextStyle(color: textColor, fontWeight: FontWeight.bold, letterSpacing: 1)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: accentColor),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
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
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: Column(
              children: [
                Text(
                  'We value your feedback!\nShare your thoughts or report issues.',
                  style: TextStyle(color: subtitleColor, fontSize: 14),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 30),
                
                TextFormField(
                  controller: _emailController,
                  decoration: inputDecoration('Email Address', icon: Icons.email_outlined),
                  style: TextStyle(color: textColor),
                  keyboardType: TextInputType.emailAddress,
                  cursorColor: accentColor,
                ),
                const SizedBox(height: 20),
                
                TextFormField(
                  controller: _subjectController,
                  decoration: inputDecoration('Subject', icon: Icons.title),
                  style: TextStyle(color: textColor),
                  cursorColor: accentColor,
                ),
                const SizedBox(height: 20),
                
                DropdownButtonFormField<String>(
                  value: _feedbackType,
                  decoration: inputDecoration('Feedback Type', icon: Icons.category_outlined),
                  items: _type
                      .map((type) => DropdownMenuItem(value: type, child: Text(type)))
                      .toList(),
                  onChanged: (value) => setState(() => _feedbackType = value),
                  dropdownColor: const Color(0xFF03191C), // Dark dropdown
                  style: TextStyle(color: textColor, fontSize: 16),
                  icon: Icon(Icons.keyboard_arrow_down, color: accentColor),
                ),
                const SizedBox(height: 20),
                
                TextFormField(
                  controller: _descriptionController,
                  decoration: inputDecoration('Type here...', icon: Icons.description_outlined),
                  style: TextStyle(color: textColor),
                  maxLines: 5,
                  cursorColor: accentColor,
                ),
                const SizedBox(height: 20),
        
                // Image Picker Button
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    icon: Icon(_base64Image == null ? Icons.add_photo_alternate : Icons.check_circle, 
                          color: _base64Image == null ? accentColor : Colors.greenAccent),
                    label: Text(
                      _base64Image == null ? 'Attach Screenshot' : 'Image Attached',
                      style: TextStyle(color: textColor),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: _base64Image == null ? inputBorderColor : Colors.greenAccent),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    onPressed: _pickimg,
                  ),
                ),
        
                const SizedBox(height: 40),
                
                // Submit Button (Neon Style)
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: _addFeedback,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: Ink(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [accentColor, Colors.tealAccent]),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                           BoxShadow(color: accentColor.withOpacity(0.4), blurRadius: 12, offset: const Offset(0, 4))
                        ]
                      ),
                      child: Container(
                        alignment: Alignment.center,
                        child: const Text("Submit Feedback",
                          style: TextStyle(
                            color: Colors.black, 
                            fontWeight: FontWeight.bold, 
                            fontSize: 16,
                            letterSpacing: 1
                          )
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}