import 'package:flutter/material.dart';
import 'pages/home_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool isEnglish = false;

  void _toggleLanguage(bool value) {
    setState(() {
      isEnglish = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: isEnglish ? 'Dino World' : '恐龙世界',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFFB6C1),
          primary: const Color(0xFFFF9A9E),
          secondary: const Color(0xFFFECFEF),
          background: const Color(0xFFFFF5F5),
        ),
        scaffoldBackgroundColor: const Color(0xFFFFF5F5),
      ),
      home: HomePage(
        isEnglish: isEnglish,
        toggleLanguage: _toggleLanguage,
      ),
    );
  }
}
