import 'package:flutter/material.dart';
import 'package:v3_climatica_app/theme/app_colors.dart';

class AppTextStyles {
  // Display
  static TextStyle displayLarge({Color? color}) => const TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w400,
  ).copyWith(color: color ?? AppColors.text);

  static TextStyle displayLargeBold({Color? color}) => const TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w700,
  ).copyWith(color: color ?? AppColors.text);

  static TextStyle displayMedium({Color? color}) => const TextStyle(
    fontSize: 21,
    fontWeight: FontWeight.w400,
  ).copyWith(color: color ?? AppColors.text);

  // Title
  static TextStyle titleLarge({Color? color}) => const TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w400,
  ).copyWith(color: color ?? AppColors.text);

  static TextStyle titleLargeBold({Color? color}) => const TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w700,
  ).copyWith(color: color ?? AppColors.text);

  // Body
  static TextStyle bodyLarge({Color? color}) => const TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
  ).copyWith(color: color ?? AppColors.text);

  static TextStyle bodyLargeBold({Color? color}) => const TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w700,
  ).copyWith(color: color ?? AppColors.text);

  static TextStyle bodyMedium({Color? color}) => const TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
  ).copyWith(color: color ?? AppColors.text);

  static TextStyle bodyMediumUnderline({Color? color}) => TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    decoration: TextDecoration.underline,
    decorationColor: color ?? AppColors.text,
  ).copyWith(color: color ?? AppColors.text);

  static TextStyle bodyMediumBold({Color? color}) => const TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w700,
  ).copyWith(color: color ?? AppColors.text);

  static TextStyle bodySmall({Color? color}) => const TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
  ).copyWith(color: color ?? AppColors.text);

  static TextStyle bodySmallBold({Color? color}) => const TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w700,
  ).copyWith(color: color ?? AppColors.text);

  // Lists
  static TextStyle listMedium({Color? color}) => const TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.2,
  ).copyWith(color: color ?? AppColors.text);

  static TextStyle listMediumBold({Color? color}) => const TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w700,
    height: 1.2,
  ).copyWith(color: color ?? AppColors.text);
}
