import 'package:flutter/material.dart';

class AppColors {
  // Primary & Pastel Palette
  static const Color background = Color(0xFFF6F8FB);
  static const Color cardBg = Colors.white;
  
  static const Color primary = Color(0xFF9FA8DA); // Pastel Indigo
  static const Color primaryLight = Color(0xFFC5CAE9);
  static const Color primaryDark = Color(0xFF7986CB);
  
  static const Color secondary = Color(0xFF80CBC4); // Pastel Teal
  
  // Question Statuses
  static const Color correct = Color(0xFF81C784); // Pastel Green
  static const Color incorrect = Color(0xFFE57373); // Pastel Red
  
  // Custom Accents for different subjects
  static const List<Color> pastelRainbow = [
    Color(0xFFFFCDD2), // Pastel Red
    Color(0xFFF8BBD0), // Pastel Pink
    Color(0xFFE1BEE7), // Pastel Purple
    Color(0xFFD1C4E9), // Pastel Deep Purple
    Color(0xFFC5CAE9), // Pastel Blue/Indigo
    Color(0xFFB3E5FC), // Pastel Light Blue
    Color(0xFFB2DFDB), // Pastel Teal
    Color(0xFFC8E6C9), // Pastel Green
    Color(0xFFF0F4C3), // Pastel Lime
    Color(0xFFFFF9C4), // Pastel Yellow
    Color(0xFFFFE0B2), // Pastel Orange
  ];
  
  // Text Colors
  static const Color textPrimary = Color(0xFF2C3E50);
  static const Color textSecondary = Color(0xFF7F8C8D);
  static const Color textLight = Color(0xFFBDC3C7);
  
  // Borders and Shadows
  static const Color border = Color(0xFFE2E8F0);
  static const Color shadow = Color(0x0A000000);
}
