package com.drift.vehiclecare.ui.theme

import androidx.compose.ui.graphics.Color

// =============================================================================
// COLOR PALETTE: HIGH-VISIBILITY DARK MODE / PURE BLACK THEME
// True deep black canvas with high-contrast obsidian cards, crisp borders,
// radiant electric emerald accents (#2ECC71), warm amber (#F59E0B),
// and crystal-clear typography (pure white + high-contrast light sage-silver).
// =============================================================================

// 1. Canvas & Surfaces (Crisp High-Contrast Dark Theme)
val DriftCanvasDark = Color(0xFF000000)          // True AMOLED Pure Black Canvas (#000000)
val DriftSurfaceCard = Color(0xFF131915)         // Elevated Obsidian Card Container (#131915)
val DriftSurfaceCardBorder = Color(0xFF2E3D33)   // High-Visibility Perimeter Border (#2E3D33)
val DriftSurfaceElevated = Color(0xFF1D2721)     // Nested Squircle Tiles, Action Boxes & Chips (#1D2721)
val DriftSurfaceElevatedBorder = Color(0xFF3B4E42) // High-Visibility Border for Nested Tiles (#3B4E42)

// 2. Primary Accent: Electric Emerald Green
val EmeraldPrimary = Color(0xFF2ECC71)           // Radiant Electric Emerald Green (#2ECC71)
val EmeraldBright = Color(0xFF34D37A)            // Neon Mint Active Highlight (#34D37A)
val EmeraldBadgeBg = Color(0xFF143823)           // Visible Dark Forest Emerald Badge Container (#143823)
val EmeraldBadgeBorder = Color(0xFF2ECC71)       // Vibrant Emerald Perimeter Border (#2ECC71)
val EmeraldBadgeText = Color(0xFF4ADE80)         // Ultra-Vibrant Mint-Green Badge Text (#4ADE80)
val EmeraldTrack = Color(0xFF26382C)             // Progress Bar Unfilled Track (#26382C)

// 3. Category & Alert Accents
val AccentGreen = Color(0xFF2ECC71)              // Diagnostics / OK (Neon Emerald)
val AccentAmber = Color(0xFFF59E0B)              // Fuel / Warning / Due Soon (Warm Amber)
val AccentAmberBadgeBg = Color(0xFF3D2506)       // Warm Amber Badge Background (#3D2506)
val AccentAmberBadgeBorder = Color(0xFFF59E0B)   // Amber Badge Border (#F59E0B)
val AccentAmberBadgeText = Color(0xFFFCD34D)     // Bright Amber Badge Text (#FCD34D)

val AccentCyan = Color(0xFF38BDF8)               // Service Reminders / Odometer (Electric Cyan)
val AccentPurple = Color(0xFFA855F7)             // Tyres / Documents (Lavender Purple)
val AccentRed = Color(0xFFEF4444)                // Due / Alert / Overdue (Vibrant Red)
val AccentRedBadgeBg = Color(0xFF381419)         // Alert Badge Container (#381419)
val AccentRedBadgeBorder = Color(0xFFEF4444)     // Alert Badge Border (#EF4444)
val AccentRedBadgeText = Color(0xFFFCA5A5)       // Bright Alert Badge Text (#FCA5A5)

// 4. Typography & Text Hierarchy (HIGH-CONTRAST FOR DARK MODE)
val TextPrimary = Color(0xFFFFFFFF)              // 100% Crisp Brilliant White (Headings & Key Metrics)
val TextEmerald = Color(0xFF2ECC71)              // Electric Emerald Highlight Text
val TextSecondary = Color(0xFFDCE6E1)            // High-Visibility Light Sage-Silver (Highly Legible, 88% Brightness)
val TextMuted = Color(0xFFB0C4B8)                // Clear Readable Soft Sage (Labels, Units, Metadata, 75% Brightness)
val TextDark = Color(0xFF051B0D)                 // High-Contrast Dark Text for Solid Emerald Buttons

// 5. Compatibility Tokens
val UberCanvasDark = DriftCanvasDark
val UberSurfaceCard = DriftSurfaceCard
val UberSurfaceCardBorder = DriftSurfaceCardBorder
val UberActionCircleBg = DriftSurfaceElevated
val UberPillBg = EmeraldBadgeBg
val UberPillBorder = EmeraldBadgeBorder
val UberBadgeRed = AccentRed
val UberAccentBlue = AccentCyan
val UberBadgeGreen = EmeraldPrimary
val UberDivider = Color(0xFF222D26)
val UberTextPrimary = TextPrimary
val UberTextSecondary = TextSecondary
val UberTextMuted = TextMuted

val LowerContainerBg = DriftCanvasDark
val PillBg = EmeraldPrimary
val PillText = TextDark

val CanvasWhite = Color(0xFFFFFFFF)
val NeutralLightGrey = DriftSurfaceElevated
val MatteCharcoal = DriftSurfaceCard
val MatteCharcoalDark = Color(0xFF0A0E0C)
val NearBlack = DriftCanvasDark
val TextMutedGrey = TextMuted
val TextWhite = TextPrimary
val SubtitleGrey = TextSecondary
val BorderSubtle = DriftSurfaceCardBorder
val SurfaceSoft = DriftSurfaceCard
val ActiveIndicator = EmeraldPrimary
val InactiveIcon = TextMuted
