import 'package:flutter/material.dart';

class AppColors {
  // Light theme
  static const Color primary = Color(0xFF21535E);         // Primary Light (your main blue)
  static const Color primaryLight = Color(0xFF27A9E1); // Gradient / accent
  static const Color secondary = Color(0xFF47AB34);    // Same as primary
  static const Color background = Color(0xFFFFFFFF);
  static const Color foreground = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFEFF3F6);
  static const Color text = Color(0xFF21535E);         // black for light theme
  static const Color muted = Color(0xFF6E7684);

  // input foreground color
  static const Color inputForeground = Color(0xFFDBE6E9);
  //header
  static const Color grayHeader = Color(0xFFF7F9F9);
  //header
  static const Color grayIconText = Color(0xFF878C96);

  // Generic
  static const Color success = Color(0xFF4CAF50);
  static const Color error = Color(0xFFB00020);

  //misc
  static const Color cardColor = Color(0xFFEFF3F6);
  static const Color gray = Color(0xFF999999);
  static const Color lightGray = Color(0xFFCCCCCC);
  static const Color orange = Color(0xFFE68D3F);

  // Helper gradient for usage
  static LinearGradient primaryGradient = const LinearGradient(
    colors: [primary, primaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static LinearGradient primaryGradientDark = const LinearGradient(
    colors: [primaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
