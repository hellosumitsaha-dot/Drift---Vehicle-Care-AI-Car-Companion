package com.drift.vehiclecare.ui.theme

import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.darkColorScheme
import androidx.compose.runtime.Composable

private val DriftColorScheme = darkColorScheme(
    primary = EmeraldPrimary,
    onPrimary = TextDark,
    primaryContainer = DriftSurfaceElevated,
    onPrimaryContainer = TextPrimary,
    secondary = EmeraldPrimary,
    onSecondary = TextDark,
    background = DriftCanvasDark,
    onBackground = TextPrimary,
    surface = DriftCanvasDark,
    onSurface = TextPrimary,
    surfaceVariant = DriftSurfaceCard,
    onSurfaceVariant = TextPrimary
)

@Composable
fun DriftTheme(
    content: @Composable () -> Unit
) {
    MaterialTheme(
        colorScheme = DriftColorScheme,
        typography = DriftTypography,
        shapes = DriftShapes,
        content = content
    )
}
