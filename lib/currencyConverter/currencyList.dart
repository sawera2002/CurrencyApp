import 'dart:convert';
import 'package:app_currensee/navigationBar/drawerScreen.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class CurrencylistScreen extends StatefulWidget {
  const CurrencylistScreen({super.key});

  @override
  State<CurrencylistScreen> createState() => _CurrencylistScreenState();
}

class _CurrencylistScreenState extends State<CurrencylistScreen> {
  List<Map<String, dynamic>> _currencies = [];
  List<Map<String, dynamic>> _filteredCurrencies = [];
  bool loading = true;
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchCurrencies();
  }

  void _filterCurrencies(String query) {
    final lowerQuery = query.toLowerCase();
    final filtered = _currencies.where((currency) {
      final code = currency['code'].toString().toLowerCase();
      final name = currency['name'].toString().toLowerCase();
      return code.contains(lowerQuery) || name.contains(lowerQuery);
    }).toList();

    setState(() => _filteredCurrencies = filtered);
  }

  Future<void> _fetchCurrencies() async {
    try {
      final currencyListResponse = await http.get(
        Uri.parse("https://openexchangerates.org/api/currencies.json"),
      );
      final ratesResponse = await http.get(
        Uri.parse("https://open.er-api.com/v6/latest/PKR"),
      );

      if (ratesResponse.statusCode == 200 && currencyListResponse.statusCode == 200) {
        final ratesData = jsonDecode(ratesResponse.body) as Map<String, dynamic>;
        final rates = ratesData["rates"] as Map<String, dynamic>;
        
        final currencyNames = jsonDecode(currencyListResponse.body) as Map<String, dynamic>;

        final List<Map<String, dynamic>> temp = rates.entries.map((entry) {
          final code = entry.key;
          final rate = entry.value;
          final flag = _getFlagEmoji(code.substring(0, 2));
          final name = currencyNames[code] ?? 'Unknown Currency';

          return {
            'code': code,
            'rate': rate,
            'name': name,
            'flag': flag,
          };
        }).toList();

        setState(() {
          _currencies = temp;
          _filteredCurrencies = temp;
          loading = false;
        });
      }
    } catch (e) {
      setState(() => loading = false);
      print("Error fetching currencies: $e");
    }
  }

  String _getFlagEmoji(String countryCode) {
    if (countryCode.length != 2) return '🏳️';
    return countryCode.toUpperCase().replaceAllMapped(
      RegExp(r'[A-Z]'),
      (match) =>
          String.fromCharCode(match.group(0)!.codeUnitAt(0) + 127397),
    );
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
    final cardColor = const Color(0xFF09363B).withOpacity(0.5);
    final inputBorderColor = const Color(0xFF14F1D9).withOpacity(0.3);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text("Currency List", style: TextStyle(color: textColor, fontWeight: FontWeight.bold, letterSpacing: 1)),
        centerTitle: true, // Title Centered
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: accentColor),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          color: textColor,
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
          child: loading
              ? Center(
                  child: CircularProgressIndicator(
                    color: accentColor,
                  ),
                )
              : Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                  child: Column(
                    children: [
                      // --- SEARCH BAR ---
                      Container(
                        decoration: BoxDecoration(
                          boxShadow: [
                            BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 10, offset: const Offset(0, 5))
                          ]
                        ),
                        child: TextField(
                          controller: _searchController,
                          onChanged: _filterCurrencies,
                          style: TextStyle(color: textColor),
                          cursorColor: accentColor,
                          decoration: InputDecoration(
                            hintText: "Search code or name...",
                            hintStyle: TextStyle(color: Colors.white30),
                            prefixIcon: Icon(Icons.search, color: accentColor),
                            filled: true,
                            fillColor: cardColor,
                            contentPadding: const EdgeInsets.symmetric(vertical: 15),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(color: inputBorderColor),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(color: accentColor),
                            ),
                          ),
                        ),
                      ),
                      
                      const SizedBox(height: 20),

                      // --- CURRENCY LIST ---
                      Expanded(
                        child: ListView.builder(
                          itemCount: _filteredCurrencies.length,
                          itemBuilder: (context, index) {
                            final currency = _filteredCurrencies[index];
                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              decoration: BoxDecoration(
                                color: cardColor,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: Colors.white10),
                              ),
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                leading: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colors.white10,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    currency['flag'],
                                    style: const TextStyle(fontSize: 24),
                                  ),
                                ),
                                title: Text(
                                  currency['code'],
                                  style: TextStyle(
                                      color: textColor,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16),
                                ),
                                subtitle: Text(
                                  currency['name'],
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(color: subtitleColor, fontSize: 12),
                                ),
                                trailing: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                        '${currency['rate']}',
                                        style: TextStyle(color: accentColor, fontSize: 16, fontWeight: FontWeight.bold),
                                    ),
                                    Text(
                                        'PKR',
                                        style: TextStyle(color: Colors.white30, fontSize: 10),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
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