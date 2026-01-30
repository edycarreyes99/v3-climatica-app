import 'package:flutter/material.dart';

class AppTextStyles {
  
  // Display
  static TextStyle displayLarge(Color color) => const TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w400,
      ).copyWith(color: color);

  static TextStyle displayMedium(Color color) => const TextStyle(
        fontSize: 21,
        fontWeight: FontWeight.w400,
      ).copyWith(color: color);

  // Title
  static TextStyle titleLarge(Color color) => const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w400,
      ).copyWith(color: color);

  // Body
  static TextStyle bodyLarge(Color color) => const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w400,
      ).copyWith(color: color);

  static TextStyle bodyLargeBold(Color color) => const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
      ).copyWith(color: color);

  static TextStyle bodyMedium(Color color) => const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w400,
      ).copyWith(color: color);

  static TextStyle bodyMediumBold(Color color) => const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w700,
      ).copyWith(color: color);

  static TextStyle bodySmall(Color color) => const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w400,
      ).copyWith(color: color);

  static TextStyle bodySmallBold(Color color) => const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w700,
      ).copyWith(color: color);
}
