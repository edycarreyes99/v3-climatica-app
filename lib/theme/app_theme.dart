import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_text_styles.dart';
import 'dart:io' show Platform;

class AppTheme {
  static ThemeData lightTheme() {
    final base = ThemeData.light();
  
     return ThemeData(
      fontFamily: 'Roboto',
      primaryColor: AppColors.primary,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: base.colorScheme.copyWith(
        primary: AppColors.primary,
        secondary: AppColors.secondary,
        background: const Color.fromARGB(255, 49, 29, 29),
        surface: AppColors.surface,
        onBackground: AppColors.text,
        onSurface: AppColors.text,
        error: AppColors.error,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.primary,
        iconTheme: const IconThemeData(color: Colors.white),
        titleTextStyle: AppTextStyles.titleLarge(Colors.white),
        elevation: 0,
      ),
      textTheme: TextTheme(
   
        displayLarge: AppTextStyles.displayLarge(AppColors.text ),
        displayMedium: AppTextStyles.displayMedium(AppColors.text),
        titleLarge: AppTextStyles.titleLarge(AppColors.text),
        bodyLarge: AppTextStyles.bodyLarge(AppColors.text),
        bodyMedium: AppTextStyles.bodyMedium(AppColors.text),
        bodySmall: AppTextStyles.bodySmall(AppColors.muted),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.foreground,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          )
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(
          vertical: 12,
          horizontal: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: AppColors.muted.withOpacity(0.15)),
        ),
      ),
    );
  }

  static ThemeData darkTheme() {
    final base = ThemeData.dark();

    return ThemeData(
      fontFamily: 'Roboto',
      primaryColor: AppColors.primaryDark,
      scaffoldBackgroundColor: AppColors.backgroundDark,
      colorScheme: base.colorScheme.copyWith(
        primary: AppColors.primaryDark,
        secondary: AppColors.secondary,
        background: AppColors.backgroundDark,
        surface: AppColors.surfaceDark,
        onBackground: AppColors.textDark,
        onSurface: AppColors.textDark,
      ),
      appBarTheme: AppBarTheme(
        color: AppColors.primaryDark,
        iconTheme: const IconThemeData(color: Colors.white),
        titleTextStyle: AppTextStyles.titleLarge(AppColors.textDark),
        elevation: 0,
      ),
      textTheme: TextTheme(
        displayLarge: AppTextStyles.displayLarge(AppColors.text),
        displayMedium: AppTextStyles.displayMedium(AppColors.text),
        titleLarge: AppTextStyles.titleLarge(AppColors.text),
        bodyLarge: AppTextStyles.bodyLarge(AppColors.text),
        bodyMedium: AppTextStyles.bodyMedium(AppColors.text),
        bodySmall: AppTextStyles.bodySmall(AppColors.muted),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryDark,
          foregroundColor: AppColors.foregroundDark,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: AppTextStyles.titleLarge(AppColors.textDark),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceDark,
        contentPadding: const EdgeInsets.symmetric(
          vertical: 12,
          horizontal: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.06)),
        ),
      ),
    );
  }
}
