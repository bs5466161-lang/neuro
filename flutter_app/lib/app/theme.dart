import 'package:flutter/material.dart';

class NeuroTheme {
  static const Color background = Color(0xFF060B16);
  static const Color surface = Color(0xFF0D1526);
  static const Color electricBlue = Color(0xFF2979FF);
  static const Color cyanAccent = Color(0xFF00E5FF);
  static const Color errorRed = Color(0xFFFF5252);
  static const Color successGreen = Color(0xFF00E676);

  static ThemeData darkTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: background,
      colorScheme: const ColorScheme.dark(
        primary: electricBlue,
        secondary: cyanAccent,
        surface: surface,
        error: errorRed,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
    );
  }
}
