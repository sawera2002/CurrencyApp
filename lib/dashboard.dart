import 'dart:convert';
import 'package:app_currensee/currencyConverter/converterScreen.dart';
import 'package:app_currensee/navigationBar/drawerScreen.dart';
import 'package:app_currensee/rateAlerts/news.dart';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // --- STATE VARIABLES ---
  bool isLoading = true;
  Map<String, double> liveRates = {}; // Aaj ke rates
  Map<String, double> rateChanges = {}; // Percentage Change (24h)
  List<FlSpot> chartSpots = []; // Chart ka Data
  
  // Chart Variables
  String chartCurrency = "EUR"; 
  double currentTrendPercent = 0.0;
  bool isTrendPositive = true;

  // Theme Colors
  final Color bgStart = const Color(0xFF021619);
  final Color bgEnd = const Color(0xFF05282C);
  final Color neonCyan = const Color(0xFF14F1D9);
  final Color cardColor = const Color(0xFF09363B).withOpacity(0.5);
  final Color textWhite = Colors.white;
  final Color textGrey = const Color(0xFF8E9BAE);
  final Color profitGreen = const Color(0xFF00C853);
  final Color lossRed = const Color(0xFFFF3D00);

  @override
  void initState() {
    super.initState();
    fetchMarketData();
  }

  // --- REAL API FETCHING ---
  Future<void> fetchMarketData() async {
    try {
      // 1. Dates Calculate karein
      final now = DateTime.now();
      // Frankfurter API thoda peeche chalta hai (Close prices), isliye safe side 30 days ka data lete hain
      final endDate = now;
      final startDate = now.subtract(const Duration(days: 30));
      
      final fmt = DateFormat('yyyy-MM-dd');
      final sDate = fmt.format(startDate);
      
      // 2. Currencies jo humein chahiye
      String symbols = "EUR,GBP,JPY,PKR,CAD,AUD,CNY,INR,USD";

      // 3. API Call (TimeSeries fetch karein taake History aur Current dono mil jaye)
      // Hum 'USD' ko base mante hain
      final url = Uri.parse('https://api.frankfurter.app/$sDate..?from=USD&to=$symbols');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        Map<String, dynamic> ratesHistory = data['rates'];

        // Dates ko sort karein taake latest date mil sake
        List<String> sortedDates = ratesHistory.keys.toList()..sort();
        
        // Latest aur Previous Day Data nikalein
        String todayDate = sortedDates.last;
        String yesterdayDate = sortedDates[sortedDates.length - 2];

        Map<String, dynamic> todayMap = ratesHistory[todayDate];
        Map<String, dynamic> yesterdayMap = ratesHistory[yesterdayDate];

        // 4. Percentage Change Calculate Karein
        Map<String, double> tempRates = {};
        Map<String, double> tempChanges = {};

        todayMap.forEach((key, value) {
          double todayVal = (value as num).toDouble();
          double yestVal = (yesterdayMap[key] as num).toDouble();
          
          tempRates[key] = todayVal;
          // Formula: ((New - Old) / Old) * 100
          double change = ((todayVal - yestVal) / yestVal) * 100;
          tempChanges[key] = change;
        });

        // 5. CHART DATA PREPARE KAREIN (Default EUR vs USD)
        List<FlSpot> tempSpots = [];
        int index = 0;
        for (var date in sortedDates) {
          if (ratesHistory[date][chartCurrency] != null) {
            double val = (ratesHistory[date][chartCurrency] as num).toDouble();
            tempSpots.add(FlSpot(index.toDouble(), val));
            index++;
          }
        }

        // Chart Trend Calculate
        double firstPoint = tempSpots.first.y;
        double lastPoint = tempSpots.last.y;
        double trend = ((lastPoint - firstPoint) / firstPoint) * 100;

        setState(() {
          liveRates = tempRates;
          rateChanges = tempChanges;
          chartSpots = tempSpots;
          currentTrendPercent = trend;
          isTrendPositive = trend >= 0; 
          isLoading = false;
        });
      }
    } catch (e) {
      print("Error fetching data: $e");
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      drawer: const DrawerScreen(),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text("Dashboard", style: TextStyle(color: textWhite, fontWeight: FontWeight.bold, letterSpacing: 1)),
        iconTheme: IconThemeData(color: neonCyan),
        actions: [
          Stack(
            alignment: Alignment.topRight,
            children: [
              IconButton(
                onPressed: () {
                  Navigator.pushReplacementNamed(context, '/notification');
                }, 
                icon: Icon(Icons.notifications_none_rounded, color: textWhite, size: 28),
              ),
              const Positioned(
                right: 12, top: 12,
                child: CircleAvatar(radius: 4, backgroundColor: Colors.redAccent),
              )
            ],
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [bgStart, bgEnd],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: isLoading 
          ? Center(child: CircularProgressIndicator(color: neonCyan))
          : SingleChildScrollView(
              padding: const EdgeInsets.only(top: 100, bottom: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  
                  // --- 1. DYNAMIC LIVE RATES (API DATA) ---
                  SingleChildScrollView(child: _sectionTitle("Live Market Rates")),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 115, // Thoda height badhaya
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.only(left: 20),
                      itemCount: liveRates.length,
                      itemBuilder: (context, index) {
                        String key = liveRates.keys.elementAt(index);
                        double value = liveRates[key]!;
                        double change = rateChanges[key] ?? 0.0;
                        
                        return _buildMiniRateCard(key, value, change);
                      },
                    ),
                  ),

                  const SizedBox(height: 30),

                  // --- 2. DYNAMIC CHART & SENTIMENT ---
                  _sectionTitle("Market Analysis ($chartCurrency/USD)"),
                  const SizedBox(height: 10),
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    padding: const EdgeInsets.all(16),
                    height: 200, // Height increased for better chart
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: neonCyan.withOpacity(0.1)),
                    ),
                    child: Row(
                      children: [
                        // Left: Real Chart
                        Expanded(
                          flex: 2,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("$chartCurrency Trend (30 Days)", style: TextStyle(color: textGrey, fontSize: 12)),
                              const SizedBox(height: 5),
                              Row(
                                children: [
                                  Text(
                                    "${currentTrendPercent >= 0 ? '+' : ''}${currentTrendPercent.toStringAsFixed(2)}%", 
                                    style: TextStyle(
                                      color: isTrendPositive ? profitGreen : lossRed, 
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16
                                    )
                                  ),
                                  Icon(
                                    isTrendPositive ? Icons.arrow_drop_up : Icons.arrow_drop_down,
                                    color: isTrendPositive ? profitGreen : lossRed,
                                  )
                                ],
                              ),
                              Expanded(
                                child: LineChart(
                                  LineChartData(
                                    gridData: const FlGridData(show: false),
                                    titlesData: const FlTitlesData(show: false),
                                    borderData: FlBorderData(show: false),
                                    lineTouchData: LineTouchData(
                                      touchTooltipData: LineTouchTooltipData(
                                        tooltipBgColor: Colors.black87,
                                        getTooltipItems: (touchedSpots) {
                                          return touchedSpots.map((spot) {
                                            return LineTooltipItem(
                                              spot.y.toStringAsFixed(3),
                                              const TextStyle(color: Colors.white),
                                            );
                                          }).toList();
                                        },
                                      ),
                                    ),
                                    lineBarsData: [
                                      LineChartBarData(
                                        spots: chartSpots.isNotEmpty ? chartSpots : [const FlSpot(0, 0)],
                                        isCurved: true,
                                        color: isTrendPositive ? profitGreen : lossRed, // Color changes based on trend
                                        barWidth: 2,
                                        dotData: const FlDotData(show: false),
                                        belowBarData: BarAreaData(
                                          show: true, 
                                          color: (isTrendPositive ? profitGreen : lossRed).withOpacity(0.1)
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Divider
                        Container(width: 1, color: Colors.white10, margin: const EdgeInsets.symmetric(horizontal: 15)),
                        
                        // Right: Dynamic Sentiment (Profit/Loss Probability)
                        Expanded(
                          flex: 1,
                          child: _buildDynamicSentiment(),
                        )
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),

                  // --- 3. CONVERTER BUTTON (Same as before) ---
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: InkWell(
                      onTap: () {
                         Navigator.push(context, MaterialPageRoute(builder: (context) => const ConverterScreen()));
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(colors: [neonCyan.withOpacity(0.8), Colors.teal]),
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: [BoxShadow(color: neonCyan.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 4))]
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("Currency Converter", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16)),
                                Text("Calculate exchange rates", style: TextStyle(color: Colors.black54, fontSize: 12)),
                              ],
                            ),
                            const CircleAvatar(
                              backgroundColor: Colors.white,
                              child: Icon(Icons.currency_exchange, color: Colors.teal),
                            )
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),

                  // --- 4. NEWS SECTION ---
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("Latest News", style: TextStyle(color: textWhite, fontSize: 18, fontWeight: FontWeight.bold)),
                        GestureDetector(
                          onTap: () {
                            Navigator.push(context, MaterialPageRoute(builder: (context) => const CurrencyNewsScreen()));
                          },
                          child: Text("View More", style: TextStyle(color: neonCyan, fontSize: 12)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  
                  _buildNewsItem("Forex Market Update", "USD strengthens as inflation data exceeds expectations.", "1h ago"),
                  _buildNewsItem("EUR/USD Analysis", "Euro faces resistance near 1.09 level amidst ECB talks.", "3h ago"),
                  _buildNewsItem("Crypto Volatility", "Bitcoin sees massive swings ahead of halving event.", "5h ago"),

                ],
              ),
            ),
      ),
    );
  }

  // --- WIDGET HELPER FUNCTIONS ---

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 20),
      child: Text(title, style: TextStyle(color: textWhite, fontSize: 18, fontWeight: FontWeight.bold)),
    );
  }

  // Updated Card with Real Change Data
  Widget _buildMiniRateCard(String symbol, double rate, double changePercent) {
    bool isPositive = changePercent >= 0;
    
    return Container(
      width: 140,
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(8)),
                child: Text(symbol[0], style: TextStyle(color: neonCyan, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 8),
              Text(symbol, style: TextStyle(color: textWhite, fontWeight: FontWeight.bold)),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(rate.toStringAsFixed(2), style: TextStyle(color: textWhite, fontSize: 18, fontWeight: FontWeight.bold)),
              Row(
                children: [
                  Icon(
                    isPositive ? Icons.arrow_drop_up : Icons.arrow_drop_down,
                    color: isPositive ? profitGreen : lossRed,
                    size: 18,
                  ),
                  Text(
                    "${changePercent.abs().toStringAsFixed(2)}%", 
                    style: TextStyle(color: isPositive ? profitGreen : lossRed, fontSize: 11, fontWeight: FontWeight.bold)
                  ),
                ],
              ),
            ],
          )
        ],
      ),
    );
  }

  // Dynamic Buy/Sell Logic based on Trend
  Widget _buildDynamicSentiment() {

    int buyPercent = 50;
    
    if (isTrendPositive) {
      buyPercent = 50 + (currentTrendPercent * 10).toInt().abs(); 
      if(buyPercent > 90) buyPercent = 90; // Cap max
    } else {
      buyPercent = 50 - (currentTrendPercent * 10).toInt().abs();
      if(buyPercent < 10) buyPercent = 10; // Cap min
    }
    
    int sellPercent = 100 - buyPercent;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildSentimentBar("Buy", buyPercent, profitGreen),
        const SizedBox(height: 15),
        _buildSentimentBar("Sell", sellPercent, lossRed),
      ],
    );
  }

  Widget _buildSentimentBar(String label, int percent, Color color) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: TextStyle(color: textGrey, fontSize: 10)),
            Text("$percent%", style: TextStyle(color: textWhite, fontSize: 10, fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: TweenAnimationBuilder<double>(
            duration: const Duration(seconds: 1),
            tween: Tween(begin: 0, end: percent / 100),
            builder: (context, value, _) => LinearProgressIndicator(
              value: value,
              minHeight: 6,
              backgroundColor: Colors.white10,
              color: color,
            ),
          ),
        )
      ],
    );
  }

  Widget _buildNewsItem(String title, String subtitle, String time) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12, left: 20, right: 20),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 50, height: 50,
            decoration: BoxDecoration(
              color: Colors.white10,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(Icons.newspaper, color: neonCyan),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(color: textWhite, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: textGrey, fontSize: 12)),
              ],
            ),
          ),
          Text(time, style: TextStyle(color: textGrey, fontSize: 10)),
        ],
      ),
    );
  }
}
