package com.drift.vehiclecare.ui.theme

import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Shapes
import androidx.compose.ui.unit.dp

// Rounded geometry matching the uploaded reference
// Generous rounded geometry with 40-44dp top card curves and 16-28dp pills
val DriftShapes = Shapes(
    small = RoundedCornerShape(12.dp),
    medium = RoundedCornerShape(16.dp),      // Feature pills
    large = RoundedCornerShape(28.dp),       // Bottom nav pill
    extraLarge = RoundedCornerShape(44.dp)   // Screen panels & outer container
)

val CardPanelCornerRadius = 40.dp
val ScreenOuterCornerRadius = 44.dp
val PillCornerRadius = 24.dp
val FeaturePillCornerRadius = 16.dp

