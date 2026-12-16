import 'package:flutter/material.dart';

class AppColors {
  // Primary brand colors from Pantone
  static const Color cleanBlue = Color(0xFF5BC8F5);       // Pantone 2201C
  static const Color energyGreen = Color(0xFF5CE65C);     // Pantone 802C
  static const Color techDarkBlue = Color(0xFF0A1942);    // Pantone 295C

  // Gradient variations
  static const Color cleanBlueDark = Color(0xFF2AAEDD);
  static const Color cleanBlueLight = Color(0xFF8EDCF8);
  static const Color energyGreenDark = Color(0xFF2ECC2E);
  static const Color energyGreenLight = Color(0xFF9AFF9A);
  static const Color techDarkBlueMid = Color(0xFF142255);
  static const Color techDarkBlueLight = Color(0xFF1E3A7A);

  // Main gradients
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [cleanBlue, energyGreen],
  );

  static const LinearGradient darkGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [techDarkBlue, techDarkBlueMid],
  );

  static const LinearGradient blueGreenGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [cleanBlue, energyGreen],
  );

  static const LinearGradient splashGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [techDarkBlue, Color(0xFF142255), Color(0xFF1A5276)],
  );

  static const LinearGradient cardGradientBlue = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [cleanBlue, cleanBlueDark],
  );

  static const LinearGradient cardGradientGreen = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [energyGreen, energyGreenDark],
  );

  // Background and surface
  static const Color background = Color(0xFFF0F9FF);
  static const Color surface = Colors.white;
  static const Color cardBg = Color(0xFFE8F8FF);
  static const Color textPrimary = techDarkBlue;
  static const Color textSecondary = Color(0xFF4A6080);
  static const Color textWhite = Colors.white;

  // Status colors
  static const Color online = Color(0xFF4CAF50);
  static const Color offline = Color(0xFFE53935);
  static const Color warning = Color(0xFFFFB300);
}
