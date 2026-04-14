// import 'dart:convert';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'package:intl/intl.dart';

// class NotificationScreen extends StatefulWidget {
//   const NotificationScreen({super.key});

//   @override
//   State<NotificationScreen> createState() => _NotificationScreenState();
// }

// class _NotificationScreenState extends State<NotificationScreen> {
//   List<Map<String, dynamic>> triggeredNotifications = [];
//   bool _isLoading = true;

//   @override
//   void initState() {
//     super.initState();
//     checkAlerts();
//   }

//   Future<void> checkAlerts() async {
//     try {
//       final snapshot = await FirebaseFirestore.instance.collection('save_alert').get();
      
//       if (snapshot.docs.isEmpty) {
//         setState(() => _isLoading = false);
//         return;
//       }

//       List<Map<String, dynamic>> tempNotifications = [];
//       Map<String, Map<String, dynamic>> ratesCache = {};

//       for (var doc in snapshot.docs) {
//         final data = doc.data();
//         String fromCurrency = data['from'];
//         String toCurrency = data['to'];
//         String condition = data['condition'];
//         double savedRate = double.tryParse(data['saverate'].toString()) ?? 0.0;

//         if (!ratesCache.containsKey(fromCurrency)) {
//           final url = Uri.parse("https://api.exchangerate-api.com/v4/latest/$fromCurrency");
//           final response = await http.get(url);
//           if (response.statusCode == 200) {
//             ratesCache[fromCurrency] = jsonDecode(response.body)['rates'];
//           }
//         }

//         if (ratesCache.containsKey(fromCurrency)) {
//           Map<String, dynamic> rates = ratesCache[fromCurrency]!;
//           if (rates.containsKey(toCurrency)) {
//             double currentRate = (rates[toCurrency] as num).toDouble();
//             bool isMatch = (condition == 'above' && currentRate > savedRate) ||
//                            (condition == 'below' && currentRate < savedRate);

//             if (isMatch) {
//               tempNotifications.add({
//                 'title': '$fromCurrency ➔ $toCurrency',
//                 'message': 'Target hit! Current: $currentRate ($condition $savedRate)',
//                 'time': data['createdAt'] ?? Timestamp.now(),
//               });
//             }
//           }
//         }
//       }

//       setState(() {
//         triggeredNotifications = tempNotifications;
//         _isLoading = false;
//       });

//     } catch (e) {
//       setState(() => _isLoading = false);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     // --- THEME COLORS ---
//     final gradientStartColor = const Color(0xFF021619);
//     final gradientEndColor = const Color(0xFF05282C);
//     final accentColor = const Color(0xFF14F1D9);
//     final textColor = Colors.white;
//     final subtitleColor = const Color(0xFF8E9BAE);

//     return Scaffold(
//       extendBodyBehindAppBar: true, 
//       appBar: AppBar(
//         backgroundColor: Colors.transparent,
//         title: Text('Notifications', style: TextStyle(color: textColor, fontWeight: FontWeight.bold, letterSpacing: 1)),
//         centerTitle: true,
//         elevation: 0,
//         iconTheme: IconThemeData(color: accentColor),
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back_ios_new, size: 20),
//           onPressed: () => Navigator.pushReplacementNamed(context , '/home'),
//         ),
//       ),
//       body: Container(
//         width: double.infinity,
//         height: double.infinity,
//         decoration: BoxDecoration(
//           gradient: LinearGradient(
//             colors: [gradientStartColor, gradientEndColor],
//             begin: Alignment.topCenter,
//             end: Alignment.bottomCenter,
//           ),
//         ),
//         child: _isLoading
//             ? Center(child: CircularProgressIndicator(color: accentColor))
//             : triggeredNotifications.isEmpty
//                 ? Center(
//                     child: Column(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         Icon(Icons.notifications_paused_outlined, size: 60, color: Colors.white10),
//                         const SizedBox(height: 15),
//                         Text("No alerts triggered yet", style: TextStyle(color: subtitleColor, fontSize: 16)),
//                       ],
//                     ),
//                   )
//                 : ListView.builder(
//                     padding: const EdgeInsets.only(top: 100, left: 20, right: 20, bottom: 20),
//                     itemCount: triggeredNotifications.length,
//                     itemBuilder: (context, index) {
//                       final notification = triggeredNotifications[index];
//                       // Format Time
//                       Timestamp? ts = notification['time'];
//                       String timeStr = ts != null ? DateFormat('hh:mm a').format(ts.toDate()) : 'Just now';

//                       return Container(
//                         margin: const EdgeInsets.only(bottom: 12),
//                         decoration: BoxDecoration(
//                           color: const Color(0xFF09363B).withOpacity(0.5),
//                           borderRadius: BorderRadius.circular(16),
//                           border: Border.all(color: Colors.white10),
//                           boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 4))]
//                         ),
//                         child: ListTile(
//                           contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//                           leading: Container(
//                             padding: const EdgeInsets.all(10),
//                             decoration: BoxDecoration(
//                               color: accentColor.withOpacity(0.1),
//                               shape: BoxShape.circle,
//                             ),
//                             child: Icon(Icons.notifications_active, color: accentColor, size: 24),
//                           ),
//                           title: Text(
//                             notification['title'],
//                             style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 16),
//                           ),
//                           subtitle: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               const SizedBox(height: 4),
//                               Text(notification['message'], style: TextStyle(color: Colors.white70, fontSize: 13)),
//                             ],
//                           ),
//                           trailing: Text(timeStr, style: TextStyle(color: subtitleColor, fontSize: 11)),
//                         ),
//                       );
//                     },
//                   ),
//       ),
//     );
//   }
// }
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  List<Map<String, dynamic>> triggeredNotifications = [];
  bool _isLoading = true;
  bool _isNotificationEnabled = true; // Default ON

  // Local Notifications Plugin ka object
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

  @override
  void initState() {
    super.initState();
    _loadPreferences(); // Setting load karein
    _initializeNotifications(); // Notification system start karein
    checkAlerts();
  }

  // --- 1. SETTINGS LOAD KARNA ---
  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _isNotificationEnabled = prefs.getBool('notify_on_screen') ?? true;
    });
  }

  // --- 2. SETTINGS SAVE KARNA ---
  Future<void> _toggleNotification(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notify_on_screen', value);
    setState(() {
      _isNotificationEnabled = value;
    });
  }

  // --- 3. NOTIFICATION INITIALIZE KARNA ---
  void _initializeNotifications() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher'); // App icon use karega

    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
    );

    await flutterLocalNotificationsPlugin.initialize(initializationSettings);
  }

  // --- 4. NOTIFICATION SHOW KARNA ---
  Future<void> _showLocalNotification(String title, String body, int id) async {
    // Agar user ne OFF kiya hai to notification mat dikhao
    if (!_isNotificationEnabled) return;

    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      'rate_alert_channel', // Channel ID
      'Rate Alerts', // Channel Name
      channelDescription: 'Notifications for currency rate alerts',
      importance: Importance.max,
      priority: Priority.high,
      showWhen: true,
    );
    const NotificationDetails platformChannelSpecifics =
        NotificationDetails(android: androidPlatformChannelSpecifics);

    await flutterLocalNotificationsPlugin.show(
      id, title, body, platformChannelSpecifics,
    );
  }

  Future<void> checkAlerts() async {
    try {
      final snapshot = await FirebaseFirestore.instance.collection('save_alert').get();
      
      if (snapshot.docs.isEmpty) {
        if (mounted) setState(() => _isLoading = false);
        return;
      }

      List<Map<String, dynamic>> tempNotifications = [];
      Map<String, Map<String, dynamic>> ratesCache = {};

      for (var doc in snapshot.docs) {
        final data = doc.data();
        String fromCurrency = data['from'];
        String toCurrency = data['to'];
        String condition = data['condition'];
        double savedRate = double.tryParse(data['saverate'].toString()) ?? 0.0;

        // API Call Optimization
        if (!ratesCache.containsKey(fromCurrency)) {
          final url = Uri.parse("https://api.exchangerate-api.com/v4/latest/$fromCurrency");
          final response = await http.get(url);
          if (response.statusCode == 200) {
            ratesCache[fromCurrency] = jsonDecode(response.body)['rates'];
          }
        }

        if (ratesCache.containsKey(fromCurrency)) {
          Map<String, dynamic> rates = ratesCache[fromCurrency]!;
          if (rates.containsKey(toCurrency)) {
            double currentRate = (rates[toCurrency] as num).toDouble();
            
            // Logic Check
            bool isMatch = (condition == 'below' && currentRate < savedRate) ||
                           (condition == 'above' && currentRate > savedRate);

            if (isMatch) {
              String title = '$fromCurrency ➔ $toCurrency Hit!';
              String body = 'Current: $currentRate ($condition target $savedRate)';
              
              tempNotifications.add({
                'title': title,
                'message': body,
                'time': data['createdAt'] ?? Timestamp.now(),
              });

              // --- YAHAN NOTIFICATION TRIGGER HOGA ---
              // Unique ID create kar rahe hain taki har alert alag dikhe
              int notificationId = doc.id.hashCode; 
              _showLocalNotification(title, body, notificationId);
            }
          }
        }
      }

      if (mounted) {
        setState(() {
          triggeredNotifications = tempNotifications;
          _isLoading = false;
        });
      }

    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
      print("Error checking alerts: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    // --- THEME COLORS ---
    final gradientStartColor = const Color(0xFF021619);
    final gradientEndColor = const Color(0xFF05282C);
    final accentColor = const Color(0xFF14F1D9);
    final textColor = Colors.white;
    final subtitleColor = const Color(0xFF8E9BAE);

    return Scaffold(
      extendBodyBehindAppBar: true, 
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text('Notifications', style: TextStyle(color: textColor, fontWeight: FontWeight.bold, letterSpacing: 1)),
        centerTitle: true,
        elevation: 0,
        iconTheme: IconThemeData(color: accentColor),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Navigator.pushReplacementNamed(context , '/home'),
        ),
        // --- TOGGLE SWITCH ADDED HERE ---
        actions: [
          Row(
            children: [
              Text("Alerts", style: TextStyle(color: subtitleColor, fontSize: 12)),
              Switch(
                value: _isNotificationEnabled,
                activeColor: accentColor,
                onChanged: _toggleNotification,
              ),
            ],
          )
        ],
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [gradientStartColor, gradientEndColor],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: _isLoading
            ? Center(child: CircularProgressIndicator(color: accentColor))
            : triggeredNotifications.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.notifications_paused_outlined, size: 60, color: Colors.white10),
                        const SizedBox(height: 15),
                        Text("No alerts triggered yet", style: TextStyle(color: subtitleColor, fontSize: 16)),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.only(top: 100, left: 20, right: 20, bottom: 20),
                    itemCount: triggeredNotifications.length,
                    itemBuilder: (context, index) {
                      final notification = triggeredNotifications[index];
                      Timestamp? ts = notification['time'];
                      String timeStr = ts != null ? DateFormat('hh:mm a').format(ts.toDate()) : 'Just now';

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF09363B).withOpacity(0.5),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.white10),
                          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 4))]
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          leading: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: accentColor.withOpacity(0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(Icons.notifications_active, color: accentColor, size: 24),
                          ),
                          title: Text(
                            notification['title'],
                            style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 4),
                              Text(notification['message'], style: TextStyle(color: Colors.white70, fontSize: 13)),
                            ],
                          ),
                          trailing: Text(timeStr, style: TextStyle(color: subtitleColor, fontSize: 11)),
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}