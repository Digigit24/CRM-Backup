import 'package:flutter/material.dart';

class AppColors {
  // Light theme colors - More modern and vibrant
  static const Color lightBackground = Color(0xFFF8FAFC);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightSurface = Color(0xFFFFFFFF);

  // Dark theme colors - Deeper, more sophisticated
  static const Color darkBackground = Color(0xFF0F172A);
  static const Color darkCard = Color(0xFF1E293B);
  static const Color darkSurface = Color(0xFF1E293B);

  // Modern primary colors
  static const Color primary = Color(0xFF3B82F6); // Modern blue
  static const Color primaryDark = Color(0xFF1E40AF);
  static const Color secondary = Color(0xFF8B5CF6); // Purple accent
  static const Color accent = Color(0xFF06B6D4); // Cyan accent

  // Status colors
  static const Color error = Color(0xFFEF4444);
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color info = Color(0xFF3B82F6);

  // Gradient colors for modern cards
  static const List<Color> blueGradient = [
    Color(0xFF3B82F6),
    Color(0xFF1E40AF),
  ];

  static const List<Color> purpleGradient = [
    Color(0xFF8B5CF6),
    Color(0xFF7C3AED),
  ];

  static const List<Color> greenGradient = [
    Color(0xFF10B981),
    Color(0xFF059669),
  ];

  static const List<Color> orangeGradient = [
    Color(0xFFF59E0B),
    Color(0xFFD97706),
  ];

  static const List<Color> goldenGradient = [
    Color(0xFFE6B17A),
    Color(0xFFD4A574),
  ];

  static const List<Color> redGradient = [Color(0xFFEF4444), Color(0xFFDC2626)];

  // Neutral colors
  static const Color gray50 = Color(0xFFF9FAFB);
  static const Color gray100 = Color(0xFFF3F4F6);
  static const Color gray200 = Color(0xFFE5E7EB);
  static const Color gray300 = Color(0xFFD1D5DB);
  static const Color gray400 = Color(0xFF9CA3AF);
  static const Color gray500 = Color(0xFF6B7280);
  static const Color gray600 = Color(0xFF4B5563);
  static const Color gray700 = Color(0xFF374151);
  static const Color gray800 = Color(0xFF1F2937);
  static const Color gray900 = Color(0xFF111827);
}
