import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const Color voidColor = Color(0xFF050505);
  static const Color carbon = Color(0xFF121212);
  static const Color electricIndigo = Color(0xFF6366F1);
  static const Color cyanRay = Color(0xFF06B6D4);
  static const Color mist = Color(0xFFF3F4F6);
  static const Color ash = Color(0xFF9CA3AF);
  static const Color rose = Color(0xFFE11D48);
}

class AppTextStyles {
  static TextStyle get h1 => GoogleFonts.inter(
    fontSize: 64,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.96, // -1.5% of 64
    color: AppColors.mist,
  );

  static TextStyle get h2 => GoogleFonts.inter(
    fontSize: 32,
    fontWeight: FontWeight.w600,
    color: AppColors.mist,
  );

  static TextStyle get body => GoogleFonts.inter(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.6,
    color: AppColors.mist,
  );

  static TextStyle get button => GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    letterSpacing: 1.0,
    color: AppColors.mist,
  );
}

class AppTheme {
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.voidColor,
      primaryColor: AppColors.electricIndigo,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.electricIndigo,
        secondary: AppColors.cyanRay,
        surface: AppColors.carbon,
        error: AppColors.rose,
        onSurface: AppColors.mist,
      ),
      textTheme: TextTheme(
        displayLarge: AppTextStyles.h1,
        displayMedium: AppTextStyles.h2,
        bodyMedium: AppTextStyles.body,
        labelLarge: AppTextStyles.button,
      ),
    );
  }
}
