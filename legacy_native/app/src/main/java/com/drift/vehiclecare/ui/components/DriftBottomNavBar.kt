package com.drift.vehiclecare.ui.components

import androidx.compose.animation.core.FastOutSlowInEasing
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.tween
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxWithConstraints
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material3.Icon
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import dev.chrisbanes.haze.*
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.tooling.preview.Preview
import androidx.compose.ui.unit.dp
import com.drift.vehiclecare.R
import com.drift.vehiclecare.ui.navigation.Screen

data class NavigationTabItem(
    val route: String,
    val iconRes: Int,
    val contentDescription: String
)

/**
 * Premium pill-shaped floating bottom navigation capsule with Frosted Glassmorphism effect.
 * Features a subtle dark tint, translucent body, specular refractive rim border,
 * top-half glass sheen, and glowing active indicator.
 * Preserves exact 61dp height, 260dp width, floating pill geometry, and smooth transition animation.
 * Exactly 3 core pillars:
 * 1. Home (Overview)
 * 2. Maintenance (Service & repairs)
 * 3. My Vehicle (Details & documents)
 */
@Composable
fun DriftBottomNavBar(
    currentRoute: String,
    onNavigate: (String) -> Unit,
    modifier: Modifier = Modifier,
    hazeState: HazeState? = null
) {
    val items = remember {
        listOf(
            NavigationTabItem(
                route = Screen.Home.route,
                iconRes = R.drawable.ic_home,
                contentDescription = "Home"
            ),
            NavigationTabItem(
                route = Screen.Services.route,
                iconRes = R.drawable.ic_services,
                contentDescription = "Maintenance"
            ),
            NavigationTabItem(
                route = Screen.Profile.route,
                iconRes = R.drawable.ic_profile,
                contentDescription = "My Vehicle"
            )
        )
    }

    val targetIndex = when (currentRoute) {
        Screen.Home.route -> 0
        Screen.Services.route, Screen.Reminders.route -> 1
        Screen.Profile.route -> 2
        else -> 0
    }

    BoxWithConstraints(
        modifier = modifier
            .width(260.dp)
            .height(61.dp) // Preserved exact +15px height (61dp)
            .shadow(
                elevation = 20.dp,
                shape = CircleShape,
                ambientColor = Color.Black.copy(alpha = 0.65f),
                spotColor = Color(0xFF2ECC71).copy(alpha = 0.20f)
            )
            .then(
                if (hazeState != null) {
                    Modifier.hazeChild(
                        state = hazeState,
                        shape = CircleShape,
                        style = HazeStyle(
                            tint = Color(0xFF101813).copy(alpha = 0.72f),
                            blurRadius = 32.dp,
                            noiseFactor = 0.15f
                        )
                    )
                } else {
                    Modifier
                        .clip(CircleShape)
                        .background(
                            brush = Brush.verticalGradient(
                                colors = listOf(
                                    Color(0xFF24332A).copy(alpha = 0.75f),
                                    Color(0xFF141D17).copy(alpha = 0.60f),
                                    Color(0xFF0C120E).copy(alpha = 0.75f)
                                )
                            ),
                            shape = CircleShape
                        )
                }
            )
            .clip(CircleShape)
            // Frosted glass refractive specular rim border
            .border(
                width = 1.dp,
                brush = Brush.verticalGradient(
                    colors = listOf(
                        Color.White.copy(alpha = 0.40f),       // Specular white highlight catching on top
                        Color(0xFF2ECC71).copy(alpha = 0.25f),  // Subtle emerald prism refraction
                        Color.White.copy(alpha = 0.12f),       // Translucent side glass edge
                        Color(0xFF38BDF8).copy(alpha = 0.08f)  // Soft specular edge
                    )
                ),
                shape = CircleShape
            )
    ) {
        // Top half subtle specular sheen for frosted glass depth
        Box(
            modifier = Modifier
                .fillMaxWidth()
                .height(30.dp)
                .align(Alignment.TopCenter)
                .background(
                    brush = Brush.verticalGradient(
                        colors = listOf(
                            Color.White.copy(alpha = 0.10f),
                            Color.Transparent
                        )
                    )
                )
        )

        // Navigation items centered vertically
        Row(
            modifier = Modifier.fillMaxSize(),
            verticalAlignment = Alignment.CenterVertically
        ) {
            items.forEachIndexed { index, item ->
                val isSelected = targetIndex == index

                // High visibility icon alpha animation with Fast-Slow easing
                val iconAlpha by animateFloatAsState(
                    targetValue = if (isSelected) 1.0f else 0.55f,
                    animationSpec = tween(
                        durationMillis = 250,
                        easing = FastOutSlowInEasing
                    ),
                    label = "iconAlpha"
                )

                Box(
                    modifier = Modifier
                        .weight(1f)
                        .fillMaxHeight()
                        .clickable(
                            interactionSource = remember { MutableInteractionSource() },
                            indication = null
                        ) {
                            onNavigate(item.route)
                        },
                    contentAlignment = Alignment.Center
                ) {
                    Icon(
                        painter = painterResource(id = item.iconRes),
                        contentDescription = item.contentDescription,
                        modifier = Modifier.size(22.dp),
                        tint = if (isSelected) Color(0xFF2ECC71) else Color(0xFFDCE6E1).copy(alpha = iconAlpha)
                    )
                }
            }
        }
    }
}

@Preview(showBackground = true, backgroundColor = 0xFF000000)
@Composable
fun DriftBottomNavBarPreview() {
    DriftBottomNavBar(
        currentRoute = Screen.Home.route,
        onNavigate = {}
    )
}
