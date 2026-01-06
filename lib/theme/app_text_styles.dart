import 'package:flutter/material.dart';

class AppTextStyles {
   static TextStyle displayLarge(Color color) => TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        color: color,
      );

  static TextStyle displayMedium(Color color) => TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        color: color,
      );

  static TextStyle displaySmall(Color color) => TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w500,
        color: color,
      ); 

  static TextStyle titleLarge(Color color) => TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: color,
      );

  static TextStyle bodyLarge(Color color) => TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: color,
      );

  static TextStyle bodyMedium(Color color) => TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: color,
      );

  static TextStyle bodySmall(Color color) => TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: color,
      );
}
