import 'package:flutter/material.dart';

/// Dark-home palette. Light theme maps these to Material surfaces.
class AppColors {
  AppColors._();

  static const Color background = Color(0xFF0B1220);
  static const Color surface = Color(0xFF121A2A);
  static const Color surfaceAlt = Color(0xFF152033);
  static const Color tileTop = Color(0xFF1A2C3C);
  static const Color tileBottom = Color(0xFF102436);
  static const Color accent = Color(0xFF2EE6D6);
  static const Color onAccent = Color(0xFF04201C);
  static const Color muted = Color(0xFF8B95A8);
  static const Color onSurface = Color(0xFFF2F5F8);
  static const Color navBar = Color(0xFF0E1624);

  static const Color lightBackground = Color(0xFFF4F6F8);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightText = Color(0xFF111827);
  static const Color lightMuted = Color(0xFF6B7280);
  static const Color lightBorder = Color(0xFFE5E7EB);
  static const Color lightNavSelected = Color(0xFF0F766E);

  static Color get border => Colors.white.withValues(alpha: 0.10);

  static const Radius tileRadius = Radius.circular(22);
  static const double hairline = 2;
}
