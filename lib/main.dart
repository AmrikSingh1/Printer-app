import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:printer_app/screens/get_started_screen.dart';

void main() {
  runApp(const PrinterApp());
}

class PrinterApp extends StatelessWidget {
  const PrinterApp({super.key});

  @override
  Widget build(BuildContext context) {
    final baseTextTheme = GoogleFonts.interTextTheme();
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Printify Smart Printer',
      theme: ThemeData(
        scaffoldBackgroundColor: Colors.white,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF3A52C9),
          surface: Colors.white,
        ),
        textTheme: baseTextTheme,
        useMaterial3: true,
      ),
      home: const OnboardingFlow(),
    );
  }
}
