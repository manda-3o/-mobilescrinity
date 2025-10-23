// lib/core/config/theme_config.dart
import 'package:flutter/material.dart';
import 'ui_constants.dart';

class ThemeConfig {
  static ThemeData get lightTheme {
    return ThemeData(
      primaryColor: const Color(0xFF3A7BD5),
      colorScheme: ColorScheme.fromSwatch().copyWith(
        secondary: const Color(0xFF00D2FF),
      ),
      fontFamily: 'Poppins',
      scaffoldBackgroundColor: Colors.white,
      textTheme: TextTheme(
        titleLarge: TextStyle(
            fontSize: UIConstants.headlineSize, fontWeight: FontWeight.w600),
        titleMedium: TextStyle(
            fontSize: UIConstants.titleSize, fontWeight: FontWeight.w500),
        bodyMedium: TextStyle(fontSize: UIConstants.bodySize),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF3A7BD5),
        elevation: 0,
        centerTitle: true,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
      iconTheme: const IconThemeData(size: 28.0),
      visualDensity: VisualDensity.adaptivePlatformDensity,
      // cardTheme removed for SDK compatibility; re-add with correct type if needed
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      primaryColor: const Color(0xFF1B2430),
      colorScheme: ColorScheme.fromSwatch(brightness: Brightness.dark).copyWith(
        secondary: const Color(0xFF00D2FF),
      ),
      fontFamily: 'Poppins',
      scaffoldBackgroundColor: const Color(0xFF0B0F13),
      textTheme: const TextTheme(),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF1B2430),
        elevation: 0,
        centerTitle: true,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
      iconTheme: const IconThemeData(size: 28.0),
    );
  }
}
