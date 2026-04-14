import 'package:flutter/material.dart';
import 'dart:async';

class Splashscreen extends StatefulWidget {
  const Splashscreen({super.key});

  @override
  State<Splashscreen> createState() => _SplashscreenState();
}

class _SplashscreenState extends State<Splashscreen> {
  @override
  void initState() {
    super.initState();
    Timer(const Duration(seconds: 4), () {
      Navigator.pushReplacementNamed(context, '/bottomBar');
    });
  }

  @override
  Widget build(BuildContext context) {
    final gradientStartColor = const Color(0xFF021619);
    final gradientEndColor = const Color(0xFF05282C);
    final accentColor = const Color(0xFF14F1D9);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [gradientStartColor, gradientEndColor],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                height: 120,
                width: 120,
                decoration: BoxDecoration(
                  color: const Color(0xFF09363B).withOpacity(0.5),
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(color: accentColor.withOpacity(0.3), blurRadius: 30, spreadRadius: 5),
                  ],
                  border: Border.all(color: accentColor, width: 1.5),
                ),
                child: Icon(Icons.currency_exchange_rounded, color: accentColor, size: 60),
              ),

              const SizedBox(height: 40),

              const Text(
                "CurrenSee",
                style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold, letterSpacing: 2),
              ),

              const SizedBox(height: 10),
              const Text(
                "Instant exchange at your fingertips",
                style: TextStyle(color: Colors.white54, fontSize: 14, letterSpacing: 1),
              ),

              const SizedBox(height: 80),

              CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(accentColor),
                strokeWidth: 3,
              ),
            ],
          ),
        ),
      ),
    );
  }
}