import 'dart:async';
import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:app_currensee/navigationBar/drawerScreen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class alertScreen extends StatefulWidget {
  const alertScreen({super.key});

  @override
  State<alertScreen> createState() => _alertScreenState();
}

class _alertScreenState extends State<alertScreen> {
  final _rateController = TextEditingController();
  final List<String> _currencies = ['USD','PKR','EUR','GBP','CAD'];
  final List<String> _conditions = ['below', 'above'];

  String? _selectedCondition;
  String? _toCurrency;
  String? _fromCurrency;

  @override
  void initState() {
    super.initState();
    // Initialize defaults if needed
    _toCurrency = "PKR";
    _fromCurrency = "USD";
  }

  // --- THEME COLORS ---
  final gradientStartColor = const Color(0xFF021619);
  final gradientEndColor = const Color(0xFF05282C);
  final accentColor = const Color(0xFF14F1D9); // Neon Cyan
  final textColor = Colors.white;
  final subtitleColor = const Color(0xFF8E9BAE);
  final inputFillColor = const Color(0xFF09363B).withOpacity(0.5);
  final inputBorderColor = const Color(0xFF14F1D9).withOpacity(0.3);

  Future<void> _saveAlert() async {
    final alert = _rateController.text.trim();

    if (alert.isEmpty || _fromCurrency == null || _toCurrency == null || _selectedCondition == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('All fields are required')));
      return;
    }

    try {
      await FirebaseFirestore.instance.collection('save_alert').add({
        'from': _fromCurrency,
        'to': _toCurrency,
        'condition': _selectedCondition,
        'saverate': alert,
        'createdAt': Timestamp.now(),
      });

      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Rate alert saved ✅')));

      _rateController.clear();
      setState(() {
        _selectedCondition = null;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  // --- EDIT DIALOG ---
  void _editAlertDialog(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    TextEditingController rateController = TextEditingController(text: data['saverate'].toString());
    String selectedFrom = data['from'];
    String selectedTo = data['to'];
    String selectedCondition = data['condition'];

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF03191C), // Dark Theme Background
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide(color: accentColor.withOpacity(0.3))),
          title: Text('Edit Alert', style: TextStyle(color: textColor)),
          content: StatefulBuilder(
            builder: (context, setState) {
              return SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildDropdown('Base', selectedFrom, _currencies, (val) => setState(() => selectedFrom = val!)),
                    const SizedBox(height: 12),
                    _buildDropdown('Target', selectedTo, _currencies, (val) => setState(() => selectedTo = val!)),
                    const SizedBox(height: 12),
                    _buildDropdown('Condition', selectedCondition, _conditions, (val) => setState(() => selectedCondition = val!)),
                    const SizedBox(height: 12),
                    _buildTextField('Target Rate', rateController, Icons.numbers),
                  ],
                ),
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel', style: TextStyle(color: subtitleColor)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: accentColor),
              onPressed: () async {
                await doc.reference.update({
                  'from': selectedFrom,
                  'to': selectedTo,
                  'condition': selectedCondition,
                  'saverate': rateController.text.trim(),
                });
                Navigator.pop(context);
              },
              child: const Text('Update', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text("Rate Alerts", style: TextStyle(color: textColor, fontWeight: FontWeight.bold, letterSpacing: 1)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: accentColor),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () {
            // Navigator.pushReplacementNamed(context, '/notification'); // Or pop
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
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  
                  // --- INPUT CARD ---
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: inputFillColor,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: inputBorderColor),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Create New Alert", style: TextStyle(color: accentColor, fontWeight: FontWeight.bold, fontSize: 16)),
                        const SizedBox(height: 20),
                        
                        Row(
                          children: [
                            Expanded(child: _buildDropdown('From', _fromCurrency, _currencies, (v) => setState(() => _fromCurrency = v))),
                            const SizedBox(width: 10),
                            Icon(Icons.arrow_forward, color: subtitleColor, size: 20),
                            const SizedBox(width: 10),
                            Expanded(child: _buildDropdown('To', _toCurrency, _currencies, (v) => setState(() => _toCurrency = v))),
                          ],
                        ),
                        const SizedBox(height: 15),
                        _buildDropdown('Condition', _selectedCondition, _conditions, (v) => setState(() => _selectedCondition = v)),
                        const SizedBox(height: 15),
                        _buildTextField('Notify me at rate...', _rateController, Icons.notifications_active_outlined),
                        const SizedBox(height: 20),
                        
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: _saveAlert,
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
                              ),
                              child: Container(
                                alignment: Alignment.center,
                                child: const Text('Set Alert', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16)),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // --- LIST SECTION ---
                  const SizedBox(height: 30),
                  Text('Active Alerts', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textColor)),
                  const SizedBox(height: 15),
                  
                  StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance.collection('save_alert').orderBy('createdAt', descending: true).snapshots(),
                    builder: (context, snapshots) {
                      if (snapshots.connectionState == ConnectionState.waiting) {
                        return Center(child: CircularProgressIndicator(color: accentColor));
                      }
                      if (!snapshots.hasData || snapshots.data!.docs.isEmpty) {
                        return Center(child: Text('No active alerts.', style: TextStyle(color: subtitleColor)));
                      }

                      return ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: snapshots.data!.docs.length,
                        itemBuilder: (context, index) {
                          final doc = snapshots.data!.docs[index];
                          final data = doc.data() as Map<String, dynamic>;

                          return Container(
                            margin: const EdgeInsets.symmetric(vertical: 8),
                            decoration: BoxDecoration(
                              color: const Color(0xFF09363B).withOpacity(0.4), // Darker glass
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: Colors.white10),
                            ),
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              leading: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(10)),
                                child: Icon(Icons.notification_important, color: accentColor),
                              ),
                              title: Row(
                                children: [
                                  Text('${data['from']}', style: TextStyle(color: textColor, fontWeight: FontWeight.bold)),
                                  Icon(Icons.arrow_right_alt, color: subtitleColor, size: 20),
                                  Text('${data['to']}', style: TextStyle(color: textColor, fontWeight: FontWeight.bold)),
                                ],
                              ),
                              subtitle: Text(
                                "${data['condition']} ${data['saverate']}",
                                style: TextStyle(color: accentColor, fontWeight: FontWeight.w500),
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    onPressed: () => _editAlertDialog(doc),
                                    icon: Icon(Icons.edit, color: subtitleColor, size: 20),
                                  ),
                                  IconButton(
                                    icon: Icon(Icons.delete_outline, color: Colors.redAccent.withOpacity(0.8), size: 20),
                                    onPressed: () async => await doc.reference.delete(),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
          )
        )
      ));
    }

  // --- HELPER WIDGETS ---
  Widget _buildTextField(String hint, TextEditingController controller, IconData icon) {
    return TextField(
      controller: controller,
      style: TextStyle(color: textColor),
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: hint,
        labelStyle: TextStyle(color: subtitleColor),
        filled: true,
        fillColor: const Color(0xFF03191C), // Darker inside card
        prefixIcon: Icon(icon, color: accentColor),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: Colors.white10)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: accentColor)),
      ),
    );
  }

  Widget _buildDropdown(String label, String? val, List<String> items, Function(String?) onChanged) {
    return DropdownButtonFormField<String>(
      value: val,
      dropdownColor: const Color(0xFF03191C),
      style: TextStyle(color: textColor),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: subtitleColor),
        filled: true,
        fillColor: const Color(0xFF03191C),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: Colors.white10)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: accentColor)),
      ),
      items: items.map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
      onChanged: onChanged,
    );
  }
}