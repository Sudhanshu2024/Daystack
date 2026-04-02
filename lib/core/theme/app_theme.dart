import 'package:flutter/material.dart';

class AppTheme {
  static const Color primaryTeal = Color(0xFF1D9E75);
  static const Color secondaryAmber = Color(0xFFEF9F27);
  static const Color tertiaryCoral = Color(0xFFD85A30);
  
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryTeal,
        secondary: secondaryAmber,
        tertiary: tertiaryCoral,
        brightness: Brightness.light,
      ),
      fontFamily: 'SF Pro Display', // fallback to system default
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryTeal,
        secondary: secondaryAmber,
        tertiary: tertiaryCoral,
        brightness: Brightness.dark,
      ),
    );
  }
}
