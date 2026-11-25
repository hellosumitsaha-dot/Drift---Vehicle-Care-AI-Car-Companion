import 'package:flutter/material.dart';

/// BMW Luxury Studio Color Palette inspired by media_1795493936754_73c631bb.jpg.
/// Featuring deep studio graphite gradients, titanium card surfaces, crisp white typography,
/// and monochromatic luxury styling with high-visibility accents.
class AppColors {
  AppColors._();

  // Canvas & Studio Backdrop
  static const Color canvasDark = Color(0xFF161719); // Deep Studio Charcoal Base
  static const Color studioTop = Color(0xFF36383D); // Upper Studio Vignette
  static const Color studioMid = Color(0xFF222427); // Mid Studio Charcoal
  static const Color studioBottom = Color(0xFF161719); // Bottom Deep Graphite

  // Surface Cards (Elevated Titanium Containers with subtle gradients)
  static const Color surfaceCard = Color(0xFF202226); // Primary Card Fill
  static const Color surfaceCardTop = Color(0xFF282A2F); // Card subtle top gradient
  static const Color surfaceCardBottom = Color(0xFF1D1F23); // Card subtle bottom gradient
  static const Color surfaceCardBorder = Color(0xFF383B42); // Precision Titanium Border
  static const Color surfaceElevated = Color(0xFF2B2D33); // Action Tiles & Nested Chips
  static const Color surfaceElevatedBorder = Color(0xFF454850); // Nested Tile Border

  // Primary Accent & Active Highlights
  static const Color whitePrimary = Color(0xFFFFFFFF); // 100% Crisp Brilliant White
  static const Color iceSilver = Color(0xFFE2E4E9); // Radiant Ice Silver
  static const Color activeIndicator = Color(0xFFFFFFFF); // Pure White Active Nav Indicator

  // Status & Category Accents (High Visibility)
  static const Color statusGreen = Color(0xFF4ADE80); // Optimal / Healthy
  static const Color statusGreenBadgeBg = Color(0xFF17281D);
  static const Color statusGreenBadgeBorder = Color(0xFF22C55E);

  static const Color statusAmber = Color(0xFFF59E0B); // Warning / Due Soon
  static const Color statusAmberBadgeBg = Color(0xFF332211);
  static const Color statusAmberBadgeBorder = Color(0xFFF59E0B);

  static const Color statusCyan = Color(0xFF38BDF8); // Range / Odometer / Electric
  static const Color statusPurple = Color(0xFFA78BFA); // Documents / Inspection
  static const Color statusRed = Color(0xFFEF4444); // Alert / Overdue
  static const Color statusRedBadgeBg = Color(0xFF331518);
  static const Color statusRedBadgeBorder = Color(0xFFEF4444);

  // Typography Hierarchy
  static const Color textPrimary = Color(0xFFFFFFFF); // 100% Brilliant White
  static const Color textSecondary = Color(0xFFC4C7CE); // Cool Silver (High Legibility)
  static const Color textMuted = Color(0xFF8E929A); // Refined Studio Grey
  static const Color textDark = Color(0xFF101113); // High-contrast text on solid white

  // Linear Gradient Helpers for Luxury Studio Surfaces
  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [surfaceCardTop, surfaceCardBottom],
  );

  static const LinearGradient studioBackgroundGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [studioTop, studioMid, studioBottom],
    stops: [0.0, 0.35, 1.0],
  );
}
