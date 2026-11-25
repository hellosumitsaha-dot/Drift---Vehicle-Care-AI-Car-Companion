package com.drift.vehiclecare.ui.components

import androidx.compose.foundation.border
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.drift.vehiclecare.ui.theme.InterBody
import com.drift.vehiclecare.ui.theme.LowerContainerBg
import com.drift.vehiclecare.ui.theme.PillBg
import com.drift.vehiclecare.ui.theme.PillText
import com.drift.vehiclecare.ui.theme.PoppinsHeading

/**
 * Circular owner avatar and owner/car identity rendered cleanly over the top vignette.
 * Uses crisp white and high-contrast light typography for maximum readability.
 */
@Composable
fun VehicleHeader(
    carName: String,
    ownerName: String,
    modifier: Modifier = Modifier,
    onClick: (() -> Unit)? = null
) {
    Row(
        modifier = modifier
            .then(
                if (onClick != null) Modifier.clickable { onClick() } else Modifier
            )
            .padding(vertical = 4.dp),
        verticalAlignment = Alignment.CenterVertically
    ) {
        // Circular Avatar matching Color Inspo theme
        Box(
            modifier = Modifier
                .size(44.dp)
                .clip(CircleShape)
                .background(Color(0xFF11261B))
                .border(1.dp, Color(0xFF1A432C), CircleShape),
            contentAlignment = Alignment.Center
        ) {
            Text(
                text = ownerName.take(1).uppercase(),
                color = Color(0xFF2ECC71),
                fontSize = 18.sp,
                fontWeight = FontWeight.Bold
            )
        }

        Spacer(modifier = Modifier.width(14.dp))

        Column(
            verticalArrangement = Arrangement.Center
        ) {
            Text(
                text = carName,
                fontSize = 18.sp,
                fontFamily = PoppinsHeading,
                fontWeight = FontWeight.Bold,
                color = Color.White,
                maxLines = 1,
                overflow = TextOverflow.Ellipsis
            )
            Text(
                text = ownerName,
                fontSize = 13.sp,
                fontFamily = InterBody,
                fontWeight = FontWeight.Normal,
                color = Color(0xFF94A39B),
                maxLines = 1,
                overflow = TextOverflow.Ellipsis
            )
        }
    }
}
