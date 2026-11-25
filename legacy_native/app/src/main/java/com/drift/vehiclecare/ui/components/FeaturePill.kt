package com.drift.vehiclecare.ui.components

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.drift.vehiclecare.ui.theme.DriftSurfaceCard
import com.drift.vehiclecare.ui.theme.DriftSurfaceCardBorder
import com.drift.vehiclecare.ui.theme.FeaturePillCornerRadius
import com.drift.vehiclecare.ui.theme.InterBody
import com.drift.vehiclecare.ui.theme.TextPrimary

/**
 * Compact rounded pill element styled in Color Inspo Dark Theme (#131815 with subtle #1F2822 border)
 * with crisp white text for high-end aesthetic.
 */
@Composable
fun FeaturePill(
    label: String,
    modifier: Modifier = Modifier,
    backgroundColor: Color = DriftSurfaceCard,
    textColor: Color = TextPrimary,
    borderColor: Color = DriftSurfaceCardBorder,
    onClick: (() -> Unit)? = null
) {
    Box(
        modifier = modifier
            .height(38.dp)
            .clip(RoundedCornerShape(FeaturePillCornerRadius))
            .background(backgroundColor)
            .border(
                width = 1.dp,
                color = borderColor,
                shape = RoundedCornerShape(FeaturePillCornerRadius)
            )
            .then(
                if (onClick != null) Modifier.clickable { onClick() } else Modifier
            )
            .padding(horizontal = 14.dp),
        contentAlignment = Alignment.Center
    ) {
        Text(
            text = label,
            color = textColor,
            fontFamily = InterBody,
            fontSize = 12.sp,
            fontWeight = FontWeight.SemiBold,
            maxLines = 1,
            overflow = TextOverflow.Ellipsis,
            textAlign = TextAlign.Center
        )
    }
}
