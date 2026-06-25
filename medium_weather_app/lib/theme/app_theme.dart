import 'package:flutter/material.dart';

// ==================== COLORES ====================

const Color primaryCorporativeColor =
    Color.fromARGB(255, 56, 0, 134);

const Color secondaryCorporativeColor =
    Color.fromARGB(255, 55, 212, 194);

const Color lightBackColor =
    Color.fromARGB(255, 255, 246, 246);

const Color darkBackColor =
    Color.fromARGB(255, 9, 0, 3);

// ==================== TEXT STYLES ====================

const TextStyle bodyTextStyle = TextStyle(
  fontSize: 48,
  fontWeight: FontWeight.bold,
  color: lightBackColor,
);

// ==================== APP THEME ====================

class AppTheme {
  static ThemeData darkTheme = ThemeData.dark().copyWith(
    primaryColor: secondaryCorporativeColor,
    scaffoldBackgroundColor: darkBackColor,
  );
}
