import 'package:flutter/material.dart';

class AppColors {
  // Glassmorphic accent colors
  static const Color glassBorder = Color(0x66FFFFFF);
  static const Color glassBorderLight = Color(0x99FFFFFF);
  static const Color glassFillLight = Color(0x26FFFFFF);
  static const Color glassFillDark = Color(0x1F000000);
  static const Color glassShadow = Color(0x33000000);
  static const Color glassGlow = Color(0x4D60A5FA);

  // Weather Condition Theme Gradients (Backgrounds)
  static const List<Color> sunnyGradientDay = [
    Color(0xFF1E3C72),
    Color(0xFF2A5298),
    Color(0xFF3B82F6),
    Color(0xFF60A5FA),
  ];

  static const List<Color> sunnyGradientSunset = [
    Color(0xFF2D1B4E),
    Color(0xFF7C2D12),
    Color(0xFFC2410C),
    Color(0xFFF97316),
  ];

  static const List<Color> sunnyGradientNight = [
    Color(0xFF0F172A),
    Color(0xFF1E1B4B),
    Color(0xFF312E81),
    Color(0xFF1E293B),
  ];

  static const List<Color> cloudyGradient = [
    Color(0xFF1E293B),
    Color(0xFF334155),
    Color(0xFF475569),
    Color(0xFF64748B),
  ];

  static const List<Color> rainyGradient = [
    Color(0xFF0F172A),
    Color(0xFF1E293B),
    Color(0xFF1E3A8A),
    Color(0xFF3B82F6),
  ];

  static const List<Color> thunderstormGradient = [
    Color(0xFF0B0F19),
    Color(0xFF111827),
    Color(0xFF1F2937),
    Color(0xFF374151),
  ];

  static const List<Color> snowGradient = [
    Color(0xFF0F172A),
    Color(0xFF1E293B),
    Color(0xFF38BDF8),
    Color(0xFFBAE6FD),
  ];

  static const List<Color> foggyGradient = [
    Color(0xFF111827),
    Color(0xFF1F2937),
    Color(0xFF4B5563),
    Color(0xFF9CA3AF),
  ];

  // Accent & Indicator Colors
  static const Color primaryBlue = Color(0xFF3B82F6);
  static const Color accentCyan = Color(0xFF06B6D4);
  static const Color accentAmber = Color(0xFFF59E0B);
  static const Color accentPurple = Color(0xFFA855F7);
  static const Color accentPink = Color(0xFFEC4899);
  static const Color accentGreen = Color(0xFF10B981);
  static const Color accentRed = Color(0xFFEF4444);

  // Text Colors
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xB3FFFFFF);
  static const Color textMuted = Color(0x80FFFFFF);
}
