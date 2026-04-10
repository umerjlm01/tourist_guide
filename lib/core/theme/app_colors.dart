import 'package:flutter/material.dart';

/// Centralized color palette for the Tourist Guide app.
/// Primary palette: Ocean Teal / Deep Indigo
class AppColors {
  AppColors._();

  // === Primary Colors ===
  static const Color primary = Color(0xFF0D7C8F);      // Deep teal
  static const Color primaryLight = Color(0xFF26A8BF); // Lighter teal
  static const Color primaryDark = Color(0xFF095566);  // Dark teal

  // === Secondary Colors ===
  static const Color secondary = Color(0xFF2E4057);    // Deep navy
  static const Color secondaryLight = Color(0xFF3D5A80); // Navy blue

  // === Accent Colors ===
  static const Color accent = Color(0xFFFF6B6B);       // Coral red
  static const Color accentGold = Color(0xFFFFB347);   // Golden orange (ratings)
  static const Color accentGreen = Color(0xFF4CAF82);  // Mint green

  // === Background Colors ===
  static const Color backgroundLight = Color(0xFFF5F7FA);
  static const Color backgroundDark = Color(0xFF0D1117);

  // === Surface Colors ===
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceDark = Color(0xFF161B22);

  // === Card Colors ===
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color cardDark = Color(0xFF1C2333);

  // === Text Colors ===
  static const Color textDark = Color(0xFF0D1117);
  static const Color textLight = Color(0xFFF0F6FC);
  static const Color textSecondaryLight = Color(0xFF8B949E);
  static const Color textSecondaryDark = Color(0xFF6E7681);

  // === Border Colors ===
  static const Color borderLight = Color(0xFFE1E4E8);
  static const Color borderDark = Color(0xFF30363D);

  // === Status Colors ===
  static const Color error = Color(0xFFCF6679);
  static const Color success = Color(0xFF4CAF82);
  static const Color warning = Color(0xFFFFB347);
  static const Color info = Color(0xFF26A8BF);

  // === Shimmer Colors ===
  static const Color shimmerBase = Color(0xFFE0E0E0);
  static const Color shimmerHighlight = Color(0xFFF5F5F5);
  static const Color shimmerBaseDark = Color(0xFF2C3333);
  static const Color shimmerHighlightDark = Color(0xFF3A4040);

  // === Gradient Definitions ===
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, primaryLight],
  );

  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Colors.transparent, Color(0xCC0D1117)],
  );

  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0D7C8F), Color(0xFF2E4057)],
  );

  static const LinearGradient skyGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF26A8BF), Color(0xFF0D7C8F)],
  );
}
