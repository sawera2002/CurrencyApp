import 'package:flutter/material.dart';
import 'package:pdfrx/pdfrx.dart';

class conditionScreen extends StatefulWidget {
  const conditionScreen({super.key});

  @override
  State<conditionScreen> createState() => _conditionScreenState();
}

class _conditionScreenState extends State<conditionScreen> {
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
          child: PdfViewer.asset('assets/termcondition.pdf',controller: PdfViewerController(),),
          ),
      ),
    );
  }
}