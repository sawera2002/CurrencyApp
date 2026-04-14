import 'package:flutter/material.dart';
import 'package:pdfrx/pdfrx.dart';

class PrivacyScreen extends StatefulWidget {
  const PrivacyScreen({super.key});

  @override
  State<PrivacyScreen> createState() => _PrivacyScreenState();
}

class _PrivacyScreenState extends State<PrivacyScreen> {
  final pdf = PdfViewerController();
  @override
  Widget build(BuildContext context) {
     final gradientStartColor = const Color(0xFF858E96);
    final gradientEndColor = const Color(0xFF60696B);
    return Scaffold(
      
      body:  Container(
        decoration : BoxDecoration(
          gradient: LinearGradient(
            colors: [gradientStartColor, gradientEndColor],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
        ),
        child: GestureDetector(
          onDoubleTap: (){
            pdf.zoomUp(loop:true);
          },
          child: PdfViewer.asset('assets/privacypolicy.pdf',controller: PdfViewerController(),),
          ),
      ),
    );
  }
}