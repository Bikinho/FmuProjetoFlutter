import 'package:flutter/material.dart';

class AppTheme {
  static final ThemeData themeData = ThemeData(
    brightness: Brightness.dark,
    primaryColor: const Color(0xFFC00000), // fmu_primary_red
    scaffoldBackgroundColor: const Color(0xFF212121), // app_background_dark_gray

    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFFC00000),
      foregroundColor: Colors.white,
      elevation: 4,
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFFC00000),
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 14.0, horizontal: 24.0),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8.0),
        ),
      ),
    ),
    
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: Colors.white,
      ),
    ),

    inputDecorationTheme: InputDecorationTheme(
      labelStyle: const TextStyle(color: Colors.white70),
      hintStyle: const TextStyle(color: Colors.white38),
      floatingLabelStyle: const TextStyle(color: Color(0xFFC00000)),
      focusedBorder: OutlineInputBorder(
        borderSide: const BorderSide(color: Color(0xFFC00000), width: 2.0),
        borderRadius: BorderRadius.circular(8.0),
      ),
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(color: Colors.grey.shade700, width: 1.0),
        borderRadius: BorderRadius.circular(8.0),
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8.0),
      ),
    ),

    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    ),
    
    dialogTheme: DialogThemeData(
      backgroundColor: const Color(0xFF303030),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),

    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: Color(0xFFC00000),
    ),
  );
}
