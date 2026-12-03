import 'package:flutter/material.dart';

class AppTheme {
  // Use one consistent font throughout the application.
  // Roboto is the standard Android font and Flutter will use its
  // platform fallback on platforms where Roboto is unavailable.
  static const String _appFontFamily = 'Roboto';

  static ThemeData get lightTheme {
    return ThemeData(
      brightness: Brightness.light,
      fontFamily: _appFontFamily,
      primarySwatch: Colors.blue,
      scaffoldBackgroundColor: const Color(0xFFF5F6FA),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      cardColor: Colors.white,
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.blue,
        brightness: Brightness.light,
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      fontFamily: _appFontFamily,
      scaffoldBackgroundColor: const Color(0xFF101820),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF101820),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      cardColor: const Color(0xFF192630),
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.blue,
        brightness: Brightness.dark,
      ),
    );
  }
}
