import 'package:flutter/material.dart';

class AppColors {
  static const navy = Color(0xFF1B2F4B);
  static const teal = Color(0xFF5B9FAE);
  static const tealDark = Color(0xFF3F8797);
  static const amber = Color(0xFFF2B33D);
  static const border = Color(0xFFD7E0E8);
  static const bg = Color(0xFFF7FBFC);
  static const muted = Color(0xFF6B7C8F);
  static const tint = Color(0xFFE6F2F5);
  static const danger = Color(0xFFC0392B);
}

ThemeData appTheme() {
  final base = ThemeData(useMaterial3: true, colorSchemeSeed: AppColors.teal, brightness: Brightness.light);
  return base.copyWith(
    scaffoldBackgroundColor: Colors.white,
    textTheme: base.textTheme.apply(bodyColor: AppColors.navy, displayColor: AppColors.navy),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      foregroundColor: AppColors.navy,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
  );
}
