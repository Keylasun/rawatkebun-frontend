import 'package:flutter/material.dart';
import 'screens/login_screen.dart';

void main() {
  runApp(const RawatKebunApp());
}

class RawatKebunApp extends StatelessWidget {
  const RawatKebunApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RawatKebun',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF7F5F0),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2F6649),
          surface: const Color(0xFFF7F5F0),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF7F5F0),
          foregroundColor: Color(0xFF1E2822),
          elevation: 0,
          scrolledUnderElevation: 0,
        ),
      ),
      home: const LoginScreen(),
    );
  }
}