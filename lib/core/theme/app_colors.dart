import 'package:flutter/material.dart';

/// Brand palette: green / dark green / blue / white.
class AppColors {
  AppColors._();

  static const Color primaryGreen = Color(0xFF1FA55C);
  static const Color darkGreen = Color(0xFF0D5C3B);
  static const Color deepGreen = Color(0xFF0A3D2A);
  static const Color accentBlue = Color(0xFF1E88E5);
  static const Color deepBlue = Color(0xFF0D47A1);

  static const Color white = Color(0xFFFFFFFF);
  static const Color offWhite = Color(0xFFF4F9F6);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceDark = Color(0xFF122019);
  static const Color backgroundDark = Color(0xFF0B140F);

  static const Color textPrimaryLight = Color(0xFF12261C);
  static const Color textSecondaryLight = Color(0xFF5C6F65);
  static const Color textPrimaryDark = Color(0xFFEAF5EF);
  static const Color textSecondaryDark = Color(0xFFA9C2B4);

  // Status / semantic colors used across calendar, dashboard, progress.
  static const Color statusCompleted = Color(0xFF1FA55C);
  static const Color statusVeryGood = Color(0xFF4CB944);
  static const Color statusPartial = Color(0xFFF5A623);
  static const Color statusMissed = Color(0xFFE0523A);
  static const Color statusToday = Color(0xFF1E88E5);
  static const Color statusFuture = Color(0xFFB8C4BE);

  static const Color waterBlue = Color(0xFF29B6F6);
  static const Color caloriesOrange = Color(0xFFFF9800);

  static const List<Color> confettiColors = [
    primaryGreen,
    accentBlue,
    statusPartial,
    statusVeryGood,
    deepBlue,
  ];
}
