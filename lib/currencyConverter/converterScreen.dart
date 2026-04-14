import 'dart:convert';
import 'package:app_currensee/navigationBar/drawerScreen.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ConverterScreen extends StatefulWidget {
  const ConverterScreen({super.key});

  @override
  State<ConverterScreen> createState() => _ConverterScreenState();
}

class _ConverterScreenState extends State<ConverterScreen> {
  final String? currentUserId = FirebaseAuth.instance.currentUser?.uid;
  final _amountController = TextEditingController();

  List<String> _currencies = [];
  
  String? _baseCurrency;
  String? _targetCurrency;
  String _result = '';
  bool _isLoading = false;
  bool _isDropdownLoading = true;

  @override
  void initState() {
    super.initState();
    _initializeConverter();
  }

  Future<void> _initializeConverter() async {
    await fetchCurrencies();
    await _loadSavedCurrencies();
    setState(() {
      _isDropdownLoading = false;
    });
  }

  Future<void> fetchCurrencies() async {
    final url = Uri.parse("https://api.exchangerate-api.com/v4/latest/PKR");
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _currencies = (data['rates'] as Map<String, dynamic>).keys.toList();
        });
      } else {
        setState(() => _result = "Could not load currencies.");
      }
    } catch (e) {
      setState(() => _result = "Error loading currencies.");
    }
  }

  Future<void> _loadSavedCurrencies() async {
    SharedPreferences pref = await SharedPreferences.getInstance();
    String? savedBase = pref.getString("base_currency");
    String? savedTarget = pref.getString("target_currency");

    if (_currencies.isNotEmpty) {
       if (savedBase != null && _currencies.contains(savedBase)) {
        _baseCurrency = savedBase;
      } else {
        _baseCurrency = _currencies.contains("PKR") ? "PKR" : _currencies.first;
      }

      if (savedTarget != null && _currencies.contains(savedTarget)) {
        _targetCurrency = savedTarget;
      } else {
        _targetCurrency = _currencies.contains("USD") ? "USD" : _currencies[1];
      }
    }
  }

  Future<void> _saveCurrencies() async {
    SharedPreferences pref = await SharedPreferences.getInstance();
    if (_baseCurrency != null) await pref.setString("base_currency", _baseCurrency!);
    if (_targetCurrency != null) await pref.setString("target_currency", _targetCurrency!);
  }

  Future<void> _convert() async {
    final amount = double.tryParse(_amountController.text.trim());

    if (amount == null || amount <= 0 || _baseCurrency == null || _targetCurrency == null) {
      setState(() => _result = "Enter valid amount");
      return;
    }

    setState(() => _isLoading = true);

    try {
      final url = Uri.parse("https://api.exchangerate-api.com/v4/latest/$_baseCurrency");
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final rate = data["rates"][_targetCurrency]; 
        final converted = amount * rate;

        setState(() {
          _result = "${converted.toStringAsFixed(2)} $_targetCurrency";
        });

        if (currentUserId != null) {
          await FirebaseFirestore.instance.collection("conversions").add({
            "amount": amount,
            "base": _baseCurrency,
            "target": _targetCurrency,
            "rate": rate,
            "converted": converted,
            "timestamp": FieldValue.serverTimestamp(),
            "userId": currentUserId,
          });
        }
      } else {
        setState(() => _result = "Failed to fetch rates.");
      }
    } catch (e) {
      setState(() => _result = "Error: $e");
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final gradientStartColor = const Color(0xFF021619);
    final gradientEndColor = const Color(0xFF05282C);
    final accentColor = const Color(0xFF14F1D9); // Neon Cyan
    final textColor = Colors.white;
    final subtitleColor = const Color(0xFF8E9BAE);
    final inputFillColor = const Color(0xFF09363B).withOpacity(0.5); 
    final inputBorderColor = const Color(0xFF14F1D9).withOpacity(0.3);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text("Currency Converter", style: TextStyle(color: textColor, fontWeight: FontWeight.bold, letterSpacing: 1)),
        centerTitle: true, // Title Centered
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
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                
                const SizedBox(height: 20),
                
                // --- AMOUNT INPUT ---
                Text("Amount", style: TextStyle(color: subtitleColor, fontSize: 14)),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _amountController,
                  style: TextStyle(color: textColor, fontSize: 18, fontWeight: FontWeight.bold),
                  keyboardType: TextInputType.number,
                  cursorColor: accentColor,
                  decoration: InputDecoration(
                    hintText: "0.00",
                    hintStyle: TextStyle(color: Colors.white24),
                    filled: true,
                    fillColor: inputFillColor,
                    enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: inputBorderColor)),
                    focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: accentColor)),
                    prefixIcon: Icon(Icons.attach_money, color: accentColor),
                  ),
                ),

                const SizedBox(height: 25),

                // --- DROPDOWNS ---
                _isDropdownLoading
                    ? Center(child: CircularProgressIndicator(color: accentColor))
                    : Row(
                        children: [
                          // Base Currency
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("From", style: TextStyle(color: subtitleColor, fontSize: 14)),
                                const SizedBox(height: 8),
                                DropdownButtonFormField<String>(
                                  value: _baseCurrency,
                                  dropdownColor: const Color(0xFF03191C), // Dark dropdown menu
                                  style: TextStyle(color: textColor, fontSize: 16, fontWeight: FontWeight.bold),
                                  icon: Icon(Icons.keyboard_arrow_down, color: accentColor),
                                  decoration: InputDecoration(
                                    filled: true,
                                    fillColor: inputFillColor,
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(16),
                                      borderSide: BorderSide(color: inputBorderColor)
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(16),
                                      borderSide: BorderSide(color: accentColor)
                                    ),
                                  ),
                                  items: _currencies.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                                  onChanged: (value) {
                                    setState(() => _baseCurrency = value);
                                    _saveCurrencies();
                                  },
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(width: 15),
                          
                          // Swap Icon (Visual Only)
                          Padding(
                            padding: const EdgeInsets.only(top: 24),
                            child: Icon(Icons.swap_horiz, color: Colors.white30, size: 30),
                          ),
                          
                          const SizedBox(width: 15),

                          // Target Currency
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("To", style: TextStyle(color: subtitleColor, fontSize: 14)),
                                const SizedBox(height: 8),
                                DropdownButtonFormField<String>(
                                  value: _targetCurrency,
                                  dropdownColor: const Color(0xFF03191C),
                                  style: TextStyle(color: textColor, fontSize: 16, fontWeight: FontWeight.bold),
                                  icon: Icon(Icons.keyboard_arrow_down, color: accentColor),
                                  decoration: InputDecoration(
                                    filled: true,
                                    fillColor: inputFillColor,
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(16),
                                      borderSide: BorderSide(color: inputBorderColor)
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(16),
                                      borderSide: BorderSide(color: accentColor)
                                    ),
                                  ),
                                  items: _currencies.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                                  onChanged: (value) {
                                    setState(() => _targetCurrency = value);
                                    _saveCurrencies();
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                const SizedBox(height: 40),

                // --- CONVERT BUTTON ---
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _convert,
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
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
                        child: _isLoading
                            ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.black))
                            : const Text("CONVERT NOW",
                                style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.black, // Black text on Neon Button looks premium
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1
                                )),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                // --- RESULT DISPLAY ---
                Center(
                  child: Column(
                    children: [
                       if (_result.isNotEmpty && !_result.contains("Error") && !_result.contains("Enter"))
                        Text(
                          "Converted Amount", 
                          style: TextStyle(color: subtitleColor, fontSize: 12)
                        ),
                      const SizedBox(height: 5),
                      Text(
                        _result,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: accentColor, 
                          fontSize: _result.isEmpty ? 14 : 28, 
                          fontWeight: FontWeight.bold,
                          shadows: [Shadow(color: accentColor.withOpacity(0.5), blurRadius: 20)]
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                // --- HISTORY SECTION ---
                Text("Recent History",
                    style: TextStyle(
                        color: textColor,
                        fontSize: 18,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 15),
                
               // History Section
SizedBox(
  height: 250,
  child: Builder(
    builder: (context) {
      final user = FirebaseAuth.instance.currentUser;

      if (user == null) {
        return Center(child: Text("Please Login First", style: TextStyle(color: Colors.white)));
      }

      return StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("conversions")
            .where("userId", isEqualTo: user.uid)
            // .orderBy("timestamp", descending: true)
            .snapshots(),
        builder: (context, snap) {
          
          // 1. SAB SE PEHLE ERROR CHECK KAREIN (Loader se pehle)
          if (snap.hasError) {
            print("Firestore Error: ${snap.error}"); // Console ke liye
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, color: Colors.red, size: 30),
                  SizedBox(height: 10),
                  Text(
                    "Error Loading Data!", 
                    style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text(
                      "${snap.error}", // Ye Asal Error screen par dikhayega
                      style: TextStyle(color: Colors.white70, fontSize: 10),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            );
          }

          // 2. Phir Loading Check Karein
          if (snap.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator(color: Color(0xFF14F1D9)));
          }

          // 3. Phir Empty Data Check Karein
          if (!snap.hasData || snap.data!.docs.isEmpty) {
            return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.history, color: Color(0xFF8E9BAE), size: 40),
                    const SizedBox(height: 10),
                    Text("No conversions yet.", style: TextStyle(color: Color(0xFF8E9BAE))),
                    SizedBox(height: 5),
                    // Debugging ke liye User ID check
                    Text("User ID: ${user.uid.substring(0,5)}...", style: TextStyle(color: Colors.grey, fontSize: 10)),
                  ],
                ));
          }

          final docs = snap.data!.docs;

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, i) {
              final d = docs[i].data() as Map<String, dynamic>;
              return Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: Color(0xFF09363B).withOpacity(0.5),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white10)
                ),
                child: ListTile(
                  leading: Icon(Icons.currency_exchange, color: Color(0xFF14F1D9)),
                  title: Text(
                    "${d['amount']} ${d['base']} ➔ ${d['converted'].toStringAsFixed(2)} ${d['target']}",
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)
                  ),
                  subtitle: Text(
                     // Date show karne ka simple tareeqa
                     d['timestamp'] != null ? "Saved" : "Processing...",
                     style: TextStyle(color: Colors.grey, fontSize: 10)
                  ),
                ),
              );
            },
          );
        },
      );
    }
  ),
)
              ],
            ),
          ),
        ),
      ),
    );
  }
}