import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_text_styles.dart';

class AppTheme {
  static ThemeData lightTheme() {
    final base = ThemeData.light();

    return ThemeData(
      fontFamily: 'Roboto',
      primaryColor: AppColors.primary,
      scaffoldBackgroundColor: AppColors.background,
      cardColor: AppColors.cardColor,
      colorScheme: base.colorScheme.copyWith(
        primary: AppColors.primary,
        secondary: AppColors.secondary,
        onPrimary: Colors.white,
        surface: AppColors.surface,
        onSurface: AppColors.text,
        error: AppColors.error,
      ),

      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.primary,
        iconTheme: const IconThemeData(color: AppColors.primary),
        titleTextStyle: AppTextStyles.titleLarge(AppColors.primary),
        elevation: 0,
      ),

      textTheme: TextTheme(
        displaySmall: AppTextStyles.displaySmall(AppColors.text),
        displayLarge: AppTextStyles.displayLarge(AppColors.text),
        displayMedium: AppTextStyles.displayMedium(AppColors.text),
        titleLarge: AppTextStyles.titleLarge(AppColors.text),
        bodyLarge: AppTextStyles.bodyLarge(AppColors.text),
        bodyMedium: AppTextStyles.bodyMedium(AppColors.text),
        bodySmall: AppTextStyles.bodySmall(AppColors.muted),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          textStyle: AppTextStyles.titleLarge(Colors.white),
          padding: const EdgeInsets.symmetric(vertical: 14),
          disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.4),
          disabledForegroundColor: Colors.white.withValues(alpha: 0.8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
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
          borderSide: BorderSide(
            color: AppColors.muted.withValues(alpha: 0.15),
          ),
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
      cardColor: AppColors.cardColor,
      colorScheme: base.colorScheme.copyWith(
        primary: AppColors.primaryDark,
        secondary: AppColors.secondary,
        onPrimary: Colors.white,
        surface: AppColors.surfaceDark,
        onSurface: AppColors.textDark,
      ),

      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.primaryDark,
        iconTheme: const IconThemeData(color: Colors.white),
        titleTextStyle: AppTextStyles.titleLarge(AppColors.textDark),
        elevation: 0,
      ),

      textTheme: TextTheme(
        displayLarge: AppTextStyles.displayLarge(AppColors.textDark),
        displayMedium: AppTextStyles.displayMedium(AppColors.textDark),
        titleLarge: AppTextStyles.titleLarge(AppColors.textDark),
        bodyLarge: AppTextStyles.bodyLarge(AppColors.textDark),
        bodyMedium: AppTextStyles.bodyMedium(AppColors.textDark),
        bodySmall: AppTextStyles.bodySmall(AppColors.muted),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryDark,
          foregroundColor: Colors.white, // ✔ TEXTO BLANCO EN DARK
          textStyle: AppTextStyles.titleLarge(Colors.white),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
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
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.06)),
        ),
      ),
    );
  }
}
