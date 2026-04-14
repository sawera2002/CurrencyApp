import 'dart:convert';
import 'package:app_currensee/navigationBar/drawerScreen.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:fl_chart/fl_chart.dart';
import 'package:url_launcher/url_launcher.dart';

class CurrencyNewsScreen extends StatefulWidget {
  const CurrencyNewsScreen({super.key});

  @override
  State<CurrencyNewsScreen> createState() => _CurrencyNewsScreenState();
}

class _CurrencyNewsScreenState extends State<CurrencyNewsScreen> {
  bool isLoading = true;
  List articles = [];
  Map<String, double> rates = {};

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  Future<void> fetchData() async {
    await Future.wait([
      fetchRates(),
      fetchNews(),
    ]);
  }

  Future<void> fetchRates() async {
    try {
      final response = await http.get(Uri.parse('https://open.er-api.com/v6/latest/USD'));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final rateData = data['rates'] as Map<String, dynamic>;
        setState(() {
          rates = {
            'PKR': rateData['PKR'] * 1.0,
            'EUR': rateData['EUR'] * 1.0,
            'INR': rateData['INR'] * 1.0,
            'GBP': rateData['GBP'] * 1.0,
            'JPY': rateData['JPY'] * 1.0,
          };
        });
      }
    } catch (e) {
      print("Error fetching rates: $e");
    }
  }

  Future<void> fetchNews() async {
    try {
      final url = Uri.parse(
          'https://newsapi.org/v2/everything?q=forex OR currency OR "exchange rate"&language=en&sortBy=publishedAt&apiKey=a2b5978d81ca424782515ef7cfad9c2c');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          articles = data['articles'];
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  void _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw Exception('Could not launch $url');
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

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text("Market & News", style: TextStyle(color: textColor, fontWeight: FontWeight.bold, letterSpacing: 1)),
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
        child: isLoading
            ? Center(child: CircularProgressIndicator(color: accentColor))
            : RefreshIndicator(
                color: accentColor,
                backgroundColor: gradientEndColor,
                onRefresh: fetchData,
                child: ListView(
                  padding: const EdgeInsets.only(top: 100, bottom: 20),
                  children: [
                    if (rates.isNotEmpty) _buildMarketChart(accentColor, textColor),
        
                    const SizedBox(height: 25),
                    
                    // News Header
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Row(
                        children: [
                          Icon(Icons.newspaper, color: accentColor, size: 20),
                          const SizedBox(width: 10),
                          Text(
                            "Latest News",
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textColor),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 15),
        
                    // News List
                    ...articles.take(10).map((article) => Container(
                          margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                          decoration: BoxDecoration(
                            color: const Color(0xFF09363B).withOpacity(0.4), // Glass effect
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.white10),
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(16),
                              onTap: () {
                                if (article['url'] != null) {
                                  _launchURL(article['url']);
                                }
                              },
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: article['urlToImage'] != null
                                          ? Image.network(
                                              article['urlToImage'],
                                              width: 80,
                                              height: 80,
                                              fit: BoxFit.cover,
                                              errorBuilder: (context, error, stackTrace) => Container(width: 80, height: 80, color: Colors.black26, child: Icon(Icons.broken_image, color: Colors.white24)),
                                            )
                                          : Container(
                                              width: 80,
                                              height: 80,
                                              color: Colors.black26,
                                              child: Icon(Icons.image_not_supported, color: Colors.white24),
                                            ),
                                    ),
                                    const SizedBox(width: 15),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            article['title'] ?? 'No Title',
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              color: textColor,
                                              fontWeight: FontWeight.w600,
                                              fontSize: 14,
                                              height: 1.2
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          Row(
                                            children: [
                                              Icon(Icons.source, size: 12, color: accentColor),
                                              const SizedBox(width: 4),
                                              Expanded(
                                                child: Text(
                                                  article['source']['name'] ?? 'Unknown',
                                                  style: TextStyle(color: subtitleColor, fontSize: 11),
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        )),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
      ),
    );
  }

  // --- CHART WIDGET ---
  Widget _buildMarketChart(Color accentColor, Color textColor) {
    final items = rates.entries.toList();
    final spots = List.generate(
      items.length,
      (i) => FlSpot(i.toDouble(), items[i].value / 100),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            "Market Overview (Base USD)",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: textColor),
          ),
        ),
        const SizedBox(height: 15),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          height: 220,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF09363B).withOpacity(0.3),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: accentColor.withOpacity(0.2)),
          ),
          child: LineChart(
            LineChartData(
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                getDrawingHorizontalLine: (_) => FlLine(color: Colors.white.withOpacity(0.05), strokeWidth: 1),
              ),
              borderData: FlBorderData(show: false),
              titlesData: FlTitlesData(
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 22,
                    getTitlesWidget: (value, _) {
                      int index = value.toInt();
                      if (index >= 0 && index < items.length) {
                        return Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Text(items[index].key, style: TextStyle(color: Colors.white54, fontSize: 10, fontWeight: FontWeight.bold)),
                        );
                      }
                      return const SizedBox();
                    },
                  ),
                ),
                leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              ),
              lineBarsData: [
                LineChartBarData(
                  spots: spots,
                  isCurved: true,
                  gradient: LinearGradient(colors: [accentColor, Colors.tealAccent]),
                  barWidth: 3,
                  isStrokeCapRound: true,
                  belowBarData: BarAreaData(
                    show: true,
                    gradient: LinearGradient(
                      colors: [accentColor.withOpacity(0.2), Colors.transparent],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                  dotData: FlDotData(
                    show: true,
                    getDotPainter: (spot, percent, barData, index) =>
                      FlDotCirclePainter(radius: 3, color: Colors.white, strokeWidth: 1, strokeColor: accentColor),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}