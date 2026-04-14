import 'package:app_currensee/authentication/changePassword.dart';
import 'package:app_currensee/authentication/resetPassword.dart';
import 'package:app_currensee/drawermenus/feedback.dart';
import 'package:app_currensee/drawermenus/help&support.dart';
import 'package:app_currensee/rateAlerts/news.dart';
import 'package:app_currensee/rateAlerts/notificationScreen.dart';
import 'package:app_currensee/setting/pdfScreen.dart';
import 'package:app_currensee/navigationBar/bottomBar.dart';
import 'package:app_currensee/rateAlerts/alert.dart';
import 'package:app_currensee/authentication/login.dart';
import 'package:app_currensee/authentication/register.dart';
import 'package:app_currensee/authentication/splashScreen.dart';
import 'package:app_currensee/currencyConverter/converterScreen.dart';
import 'package:app_currensee/currencyConverter/currencyList.dart';
import 'package:app_currensee/currencyConverter/historyScreen.dart';
import 'package:app_currensee/dashboard.dart';
import 'package:app_currensee/rateAlerts/exchangeRate.dart';
import 'package:app_currensee/setting/privacy&policy.dart';
import 'package:app_currensee/setting/settingScreen.dart';
import 'package:app_currensee/setting/term&condition.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

void main() async{
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: FirebaseOptions(
       apiKey: "AIzaSyCPVWZhM6FxXnJb7FOG10Kdeq434oVOI5k",
  authDomain: "currenseeapp-20f6f.firebaseapp.com",
  projectId: "currenseeapp-20f6f",
  // storageBucket: "currenseeapp-20f6f.firebasestorage.app", 
  messagingSenderId: "306262270719",
  appId: "1:306262270719:web:1f8e86426f46ff1c0322ca",
  measurementId: "G-MPRH1L16YG"
      ),
  );
  
  runApp(
   const MyApp());
      
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CurrenSee App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
            
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const Splashscreen(),
      routes: {
        //authentication
        '/register' : (context) => RegisterScreen(),
        '/login' : (context) => LoginScreen(),
        '/forgetPassword' : (context) => ResetPassword(),
         '/changepassword' : (context) => ChangePasswordScreen(),
          // navigation menus ,
        '/bottomBar' : (context) => BottomnavigationScreen(),
        '/home' : (context) => HomeScreen(),
        '/converter' : (context) => ConverterScreen(),
        '/news' : (context) => CurrencyNewsScreen(),
        '/exchangerate' : (context) => exchangeScreen(targetCurrency: 'PKR',),
        '/alert' : (context) => alertScreen(),
        // drawer list items
        '/list' : (context) => CurrencylistScreen(),
        '/history' : (context) => HistoryScreen(),
        '/feedback' : (context) => FeedbackScreen(),
         '/help&support' : (context) => HelpAndSupportScreen(),
        //  setting Screen
        '/setting' : (context) => SettingsScreen(),
         '/pdf' : (context) => PdfScreen(),
         '/privacy&policy' : (context) => PrivacyScreen(),
         '/terms&condition' : (context) => conditionScreen(),
         '/notification' : (context) => NotificationScreen(),

      },
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});


  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int _counter = 0;

  void _incrementCounter() {
    setState(() {
      // This call to setState tells the Flutter framework that something has
      // changed in this State, which causes it to rerun the build method below
      // so that the display can reflect the updated values. If we changed
      // _counter without calling setState(), then the build method would not be
      // called again, and so nothing would appear to happen.
      _counter++;
    });
  }

  @override
  Widget build(BuildContext context) {
    // This method is rerun every time setState is called, for instance as done
    // by the _incrementCounter method above.
    //
    // The Flutter framework has been optimized to make rerunning build methods
    // fast, so that you can just rebuild anything that needs updating rather
    // than having to individually change instances of widgets.
    return Scaffold(
      appBar: AppBar(
        // TRY THIS: Try changing the color here to a specific color (to
        // Colors.amber, perhaps?) and trigger a hot reload to see the AppBar
        // change color while the other colors stay the same.
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        // Here we take the value from the MyHomePage object that was created by
        // the App.build method, and use it to set our appbar title.
        title: Text(widget.title),
      ),
      body: Center(
        // Center is a layout widget. It takes a single child and positions it
        // in the middle of the parent.
        child: Column(
          // Column is also a layout widget. It takes a list of children and
          // arranges them vertically. By default, it sizes itself to fit its
          // children horizontally, and tries to be as tall as its parent.
          //
          // Column has various properties to control how it sizes itself and
          // how it positions its children. Here we use mainAxisAlignment to
          // center the children vertically; the main axis here is the vertical
          // axis because Columns are vertical (the cross axis would be
          // horizontal).
          //
          // TRY THIS: Invoke "debug painting" (choose the "Toggle Debug Paint"
          // action in the IDE, or press "p" in the console), to see the
          // wireframe for each widget.
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Text('You have pushed the button this many times:'),
            Text(
              '$_counter',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _incrementCounter,
        tooltip: 'Increment',
        child: const Icon(Icons.add),
      ), // This trailing comma makes auto-formatting nicer for build methods.
    );
  }
}
