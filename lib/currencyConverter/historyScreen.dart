import 'package:app_currensee/navigationBar/drawerScreen.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart'; // Ensure intl is imported for date formatting

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final String? currentUserId = FirebaseAuth.instance.currentUser?.uid;
  
  
  // Delete Function Logic moved outside Build
  Future<void> _deleteRecord(String id) async {
    await FirebaseFirestore.instance.collection('conversions').doc(id).delete();
  }

  @override
  Widget build(BuildContext context) {
    // --- THEME COLORS ---
    final gradientStartColor = const Color(0xFF021619);
    final gradientEndColor = const Color(0xFF05282C);
    final accentColor = const Color(0xFF14F1D9);
    final cardColor = const Color(0xFF09363B).withOpacity(0.5);
    final textColor = Colors.white;
    final subtitleColor = const Color(0xFF8E9BAE);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text("History", style: TextStyle(color: textColor, fontWeight: FontWeight.bold, letterSpacing: 1)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: accentColor), // Neon Back Arrow
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      drawer: const DrawerScreen(),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [gradientStartColor, gradientEndColor],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: StreamBuilder<QuerySnapshot>(
            
            stream: FirebaseFirestore.instance
                .collection('conversions')
            .where("userId", isEqualTo: currentUserId)
                // .orderBy('timestamp', descending: true)
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(child: CircularProgressIndicator(color: accentColor));
              }

              final docs = snapshot.data?.docs ?? [];

              if (docs.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.history_toggle_off, color: subtitleColor, size: 50),
                      const SizedBox(height: 10),
                      Text('No history found', style: TextStyle(color: subtitleColor)),
                    ],
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                itemCount: docs.length,
                itemBuilder: (context, index) {
                  final docSnap = docs[index];
                  final data = docSnap.data()! as Map<String, dynamic>;

                  // Safe Data Parsing
                  final amount = data['amount'] ?? 0;
                  final base = data['base'] ?? '---';
                  final target = data['target'] ?? '---';
                  final converted = (data['converted'] is num) 
                      ? (data['converted'] as num).toDouble() 
                      : 0.0;
                  
                  // Date Formatting
                  final Timestamp? ts = data['timestamp'];
                  final dateString = ts != null 
                      ? DateFormat('MMM dd, yyyy • hh:mm a').format(ts.toDate()) 
                      : 'Unknown Date';

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: cardColor, // Glass Effect
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white10),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      
                      // Leading Icon
                      leading: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white10,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(Icons.swap_vert, color: accentColor),
                      ),
                      
                      // Main Text (Conversion)
                      title: RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(text: "$amount $base", style: TextStyle(color: subtitleColor, fontSize: 13)),
                            const TextSpan(text: "  ➔  ", style: TextStyle(color: Colors.white30, fontSize: 12)),
                            TextSpan(text: "${converted.toStringAsFixed(2)} $target", style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 15)),
                          ]
                        ),
                      ),
                      
                      // Subtitle (Date)
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(dateString, style: TextStyle(color: Colors.white30, fontSize: 11)),
                      ),
                      
                      // Delete Button
                      trailing: IconButton(
                        icon: Icon(Icons.delete_outline, color: Colors.redAccent.withOpacity(0.8)),
                        onPressed: () => _confirmDelete(context, docSnap.id),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }

  // Stylish Dialog for Deletion
  void _confirmDelete(BuildContext context, String docId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF05282C), // Theme Background
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: Colors.white10)
        ),
        title: const Text("Delete Record?", style: TextStyle(color: Colors.white)),
        content: const Text(
          "This action cannot be undone.",
          style: TextStyle(color: Colors.white60),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel", style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx); // Close dialog
              await _deleteRecord(docId);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text("Delete", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}