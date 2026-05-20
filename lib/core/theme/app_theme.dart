import 'package:flutter/material.dart';

class AppTheme {
  static final BoxDecoration cardDecoration = BoxDecoration(
    color: const Color(0xFF2C2C2C),
    borderRadius: BorderRadius.circular(12),
  );

  static final BoxDecoration alertDecoration = BoxDecoration(
    color: const Color(0x1AFFB300),
    borderRadius: BorderRadius.circular(12),
    border: Border.all(color: const Color(0x4DFFB300)),
  );

  static ThemeData get darkTheme {
    return ThemeData.dark().copyWith(
      scaffoldBackgroundColor: const Color(0xFF1E1E1E),
      primaryColor: const Color(0xFF1976D2),
      colorScheme: const ColorScheme.dark(
        primary: Color(0xFF1976D2),
        secondary: Color(0xFF1E1E1E),
        surface: Color(0xFF2C2C2C),
      ),
    );
  }
}