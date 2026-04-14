import 'package:app_currensee/navigationBar/drawerScreen.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class HelpAndSupportScreen extends StatefulWidget {
  const HelpAndSupportScreen({super.key});

  @override
  State<HelpAndSupportScreen> createState() => _HelpAndSupportScreenState();
}

class _HelpAndSupportScreenState extends State<HelpAndSupportScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _messageController = TextEditingController();

  Future<void> _send() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final msg = _messageController.text.trim();

    if (name.isEmpty || email.isEmpty || msg.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill out all fields")),
      );
      return;
    }

    try {
      await FirebaseFirestore.instance.collection('helpSupport').add({
        'name': name,
        'email': email,
        'message': msg,
        'createdAt': Timestamp.now(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Message sent successfully")),
      );

      _nameController.clear();
      _emailController.clear();
      _messageController.clear();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  final List<Map<String, String>> _FAQs = [
    {
      'question': 'How can I report a bug or issue?',
      'answer': 'Go to Help & Support → Contact Support and submit the feedback form.'
    },
    {
      'question': 'Is internet required for conversion?',
      'answer': 'Yes, real-time conversion rates are fetched online.'
    },
    {
      'question': 'How to change my default currencies?',
      'answer': 'The app automatically saves your last used currencies, no manual saving needed.'
    },
    {
      'question': 'Response time for feedback?',
      'answer': 'Our team usually reviews feedback within 24–48 hours.'
    },
    {
      'question': 'What is a rate alert?',
      'answer': 'A rate alert notifies you when your selected currency reaches your desired exchange rate.'
    },
  ];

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
        title: Text("Help & Support", style: TextStyle(color: textColor, fontWeight: FontWeight.bold, letterSpacing: 1)),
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
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 10),
                Text(
                  'Frequently Asked Questions',
                  style: TextStyle(
                      color: textColor,
                      fontSize: 18,
                      fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 15),
        
                // FAQs List
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _FAQs.length,
                  itemBuilder: (context, index) {
                    final faq = _FAQs[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                        color: inputFillColor,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.white10),
                      ),
                      child: Theme(
                        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                        child: ExpansionTile(
                          iconColor: accentColor,
                          collapsedIconColor: subtitleColor,
                          title: Text(
                            faq['question']!,
                            style: TextStyle(
                                color: textColor, fontWeight: FontWeight.w600, fontSize: 14),
                          ),
                          children: [
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                              child: Text(
                                faq['answer']!,
                                style: TextStyle(color: subtitleColor, fontSize: 13),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        
                const SizedBox(height: 30),
                Divider(color: accentColor.withOpacity(0.3)),
                const SizedBox(height: 20),
        
                Text(
                  'Contact Support',
                  style: TextStyle(
                      color: textColor,
                      fontSize: 18,
                      fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 15),
        
                TextFormField(
                  controller: _nameController,
                  decoration: inputDecoration('Your Name', icon: Icons.person_outline),
                  style: TextStyle(color: textColor),
                  cursorColor: accentColor,
                ),
                const SizedBox(height: 15),
        
                TextFormField(
                  controller: _emailController,
                  decoration: inputDecoration('Email Address', icon: Icons.email_outlined),
                  style: TextStyle(color: textColor),
                  cursorColor: accentColor,
                ),
                const SizedBox(height: 15),
        
                TextFormField(
                  controller: _messageController,
                  decoration: inputDecoration('How can we help?', icon: Icons.chat_bubble_outline),
                  style: TextStyle(color: textColor),
                  maxLines: 3,
                  cursorColor: accentColor,
                ),
                const SizedBox(height: 30),
        
                // Send Button (Neon Style)
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: _send,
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
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.send, color: Colors.black),
                            const SizedBox(width: 8),
                            const Text("Send Message",
                              style: TextStyle(
                                color: Colors.black, 
                                fontWeight: FontWeight.bold, 
                                fontSize: 16
                              )
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }
}