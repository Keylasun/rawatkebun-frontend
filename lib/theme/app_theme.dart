import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color forestGreen = Color(0xFF2F6649);
  static const Color sageSoft = Color(0xFFE7F0EA);
  static const Color warmBackground = Color(0xFFF7F5F0);
  static const Color surfaceCard = Colors.white;
  static const Color borderSubtle = Color(0xFFE5E9E5);
  static const Color textPrimary = Color(0xFF1E2822);
  static const Color textSecondary = Color(0xFF5F6B64);
  static const Color amberSoft = Color(0xFFFBF3DC);
  static const Color amberText = Color(0xFF9A6B12);
  static const Color terracottaSoft = Color(0xFFFCECE8);
  static const Color terracottaText = Color(0xFFB5452F);
}

class AppTheme {
  AppTheme._();

  static ThemeData get light {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.warmBackground,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.forestGreen,
        surface: AppColors.warmBackground,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.warmBackground,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
    );
  }
}
