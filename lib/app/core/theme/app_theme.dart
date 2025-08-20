import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/theme_service.dart';
import 'color_theme.dart';

class AppTheme {
  static ThemeService get _themeService => ThemeService.to;

  static ThemeData get lightTheme {
    final baseTextTheme = _getBaseTextTheme(true);

    return ThemeData(
      brightness: Brightness.light,
      primaryColor: _themeService.primaryColor,
      scaffoldBackgroundColor: AppColors.lightBackground,
      colorScheme: ColorScheme.light(
        primary: _themeService.primaryColor,
        secondary: _themeService.secondaryColor,
        surface: AppColors.lightBackground,
      ),
      textTheme: baseTextTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: _themeService.primaryColor,
        elevation: 0,
        titleTextStyle: baseTextTheme.displayMedium?.copyWith(
          color: Colors.white,
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      cardTheme: const CardThemeData(color: AppColors.lightCard, elevation: 2),
    );
  }

  static ThemeData get darkTheme {
    final baseTextTheme = _getBaseTextTheme(false);

    return ThemeData(
      brightness: Brightness.dark,
      primaryColor: _themeService.primaryColor,
      scaffoldBackgroundColor: AppColors.darkBackground,
      colorScheme: ColorScheme.dark(
        primary: _themeService.primaryColor,
        secondary: _themeService.secondaryColor,
        surface: AppColors.darkBackground,
      ),
      textTheme: baseTextTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: _themeService.primaryColor,
        elevation: 0,
        titleTextStyle: baseTextTheme.displayMedium?.copyWith(
          color: Colors.white,
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      cardTheme: const CardThemeData(color: AppColors.darkCard, elevation: 2),
    );
  }

  static TextTheme _getBaseTextTheme(bool isLight) {
    final fontFamily = _themeService.fontFamily;
    final sizeFactor = _themeService.fontSizeFactor;
    final color = isLight ? Colors.black : Colors.white;
    final secondaryColor = isLight ? Colors.black87 : Colors.white70;
    final tertiaryColor = isLight ? Colors.black54 : Colors.white54;

    return TextTheme(
      displayLarge: GoogleFonts.getFont(
        fontFamily,
        fontSize: 24 * sizeFactor,
        fontWeight: FontWeight.bold,
        color: color,
      ),
      displayMedium: GoogleFonts.getFont(
        fontFamily,
        fontSize: 20 * sizeFactor,
        fontWeight: FontWeight.w600,
        color: color,
      ),
      displaySmall: GoogleFonts.getFont(
        fontFamily,
        fontSize: 16 * sizeFactor,
        fontWeight: FontWeight.w600,
        color: color,
      ),
      bodyLarge: GoogleFonts.getFont(
        fontFamily,
        fontSize: 16 * sizeFactor,
        fontWeight: FontWeight.normal,
        color: secondaryColor,
      ),
      bodyMedium: GoogleFonts.getFont(
        fontFamily,
        fontSize: 14 * sizeFactor,
        fontWeight: FontWeight.normal,
        color: secondaryColor,
      ),
      bodySmall: GoogleFonts.getFont(
        fontFamily,
        fontSize: 12 * sizeFactor,
        fontWeight: FontWeight.normal,
        color: tertiaryColor,
      ),
    );
  }
}
