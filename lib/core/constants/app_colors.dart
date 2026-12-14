import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary Mint Brand Colors
  static const Color primaryMint = Color(0xFF00D287);
  static const Color primaryMintDark = Color(0xFF00B06F);
  static const Color primaryMintLight = Color(0xFFE8FBF4);
  static const Color primaryMintBorder = Color(0xFF8AE8C3);

  // Accent Colors
  static const Color lavender = Color(0xFFB496E8);
  static const Color lavenderLight = Color(0xFFF4F0FC);
  static const Color lavenderBorder = Color(0xFFDCD0F6);

  static const Color peach = Color(0xFFFF8E53);
  static const Color peachLight = Color(0xFFFFF3EC);
  static const Color peachBorder = Color(0xFFFFCEB5);

  static const Color blueAccent = Color(0xFF3B82F6);
  static const Color blueLight = Color(0xFFEBF4FF);
  static const Color blueBorder = Color(0xFFBDD8FF);

  static const Color yellowAccent = Color(0xFFF59E0B);
  static const Color yellowLight = Color(0xFFFEF9C3);

  static const Color coral = Color(0xFFFF6363);
  static const Color coralLight = Color(0xFFFFEEEE);

  // Neutral Colors
  static const Color darkCharcoal = Color(0xFF18191E);
  static const Color cardDark = Color(0xFF22242A);
  static const Color cardDarkSurface = Color(0xFF2C2F36);
  static const Color black = Color(0xFF111216);
  static const Color white = Color(0xFFFFFFFF);

  // Backgrounds & Surfaces
  static const Color scaffoldBackground = Color(0xFFFAFAFC);
  static const Color cardBackground = Color(0xFFFFFFFF);
  static const Color inputBackground = Color(0xFFF3F4F7);
  static const Color pillInactive = Color(0xFFF3F4F7);
  static const Color divider = Color(0xFFEBECEF);
  static const Color borderLight = Color(0xFFEFF0F4);

  // Text Colors
  static const Color textPrimary = Color(0xFF111216);
  static const Color textSecondary = Color(0xFF8F94A3);
  static const Color textMuted = Color(0xFFA5AAB8);
  static const Color textWhite = Color(0xFFFFFFFF);
  static const Color textWhiteMuted = Color(0xFFCCCCCC);

  // States
  static const Color success = Color(0xFF00D287);
  static const Color error = Color(0xFFFF4848);
  static const Color warning = Color(0xFFF59E0B);
  static const Color info = Color(0xFF3B82F6);

  // Shadows
  static const List<BoxShadow> softCardShadow = [
    BoxShadow(
      color: Color(0x08000000),
      blurRadius: 16,
      spreadRadius: 0,
      offset: Offset(0, 4),
    ),
  ];

  static const List<BoxShadow> darkCardShadow = [
    BoxShadow(
      color: Color(0x28000000),
      blurRadius: 20,
      spreadRadius: 0,
      offset: Offset(0, 8),
    ),
  ];
}
