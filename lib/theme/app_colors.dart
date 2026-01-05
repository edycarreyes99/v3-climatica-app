import 'package:flutter/material.dart';

class AppColors {
  // Light theme
  static const Color primary = Color(0xFF21535E);         // Primary Light (your main blue)
  static const Color primaryLight = Color(0xFF27A9E1); // Gradient / accent
  static const Color secondary = Color(0xFF21535E);    // Same as primary
  static const Color background = Color(0xFFFFFFFF);
  static const Color foreground = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color text = Color(0xFF21535E);         // black for light theme
  static const Color muted = Color(0xFF6E7684);

  // Dark theme
  static const Color primaryDark = Color(0xFF21535E);  // Same color as primary light
  static const Color backgroundDark = Color(0xFF121212);
  static const Color foregroundDark = Color(0xFFFFFFFF);
  static const Color surfaceDark = Color(0xFF1E1E1E);
  static const Color textDark = Color(0xFFFFFFFF);

  // Generic
  static const Color success = Color(0xFF4CAF50);
  static const Color error = Color(0xFFB00020);

  //misc
  static const Color cardColor = Color(0xFFDBE6E9);
  static const Color gray = Color(0xFF9EABB0);
  static const Color lightGray = Color(0xFFDCEAE8);
  static const Color orange = Color(0xFFDB8746);

  // Helper gradient for usage
  static LinearGradient primaryGradient = const LinearGradient(
    colors: [primary, primaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static LinearGradient primaryGradientDark = const LinearGradient(
    colors: [primaryDark, primaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
