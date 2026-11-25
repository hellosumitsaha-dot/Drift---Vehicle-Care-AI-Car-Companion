package com.drift.vehiclecare.ui.screens.map

import android.content.Intent
import android.net.Uri
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Call
import androidx.compose.material.icons.filled.NearMe
import androidx.compose.material.icons.filled.Star
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.lifecycle.viewmodel.compose.viewModel
import com.drift.vehiclecare.R
import com.drift.vehiclecare.ui.components.DriftBottomNavBar
import com.drift.vehiclecare.ui.theme.CardPanelCornerRadius
import com.drift.vehiclecare.ui.theme.DriftCanvasDark
import com.drift.vehiclecare.ui.theme.DriftSurfaceCard
import com.drift.vehiclecare.ui.theme.DriftSurfaceCardBorder
import com.drift.vehiclecare.ui.theme.DriftSurfaceElevated
import com.drift.vehiclecare.ui.theme.DriftSurfaceElevatedBorder
import com.drift.vehiclecare.ui.theme.EmeraldBadgeBg
import com.drift.vehiclecare.ui.theme.EmeraldBadgeBorder
import com.drift.vehiclecare.ui.theme.EmeraldBadgeText
import com.drift.vehiclecare.ui.theme.EmeraldPrimary
import com.drift.vehiclecare.ui.theme.InterBody
import com.drift.vehiclecare.ui.theme.LowerContainerBg
import com.drift.vehiclecare.ui.theme.PillBg
import com.drift.vehiclecare.ui.theme.PillText
import com.drift.vehiclecare.ui.theme.PoppinsHeading
import com.drift.vehiclecare.ui.theme.TextDark
import com.drift.vehiclecare.ui.theme.TextMuted
import com.drift.vehiclecare.ui.theme.TextPrimary
import com.drift.vehiclecare.ui.theme.TextSecondary
import com.drift.vehiclecare.ui.theme.TextWhite

@Composable
fun MapScreen(
    modifier: Modifier = Modifier,
    viewModel: MapViewModel = viewModel(),
    currentRoute: String = "map",
    onNavigateToRoute: (String) -> Unit = {}
) {
    val state by viewModel.uiState.collectAsState()

    when (val currentState = state) {
        is MapUiState.Loading -> {
            Box(
                modifier = Modifier
                    .fillMaxSize()
                    .background(LowerContainerBg),
                contentAlignment = Alignment.Center
            ) {
                CircularProgressIndicator(color = PillBg)
            }
        }
        is MapUiState.Error -> {
            Box(
                modifier = Modifier
                    .fillMaxSize()
                    .background(LowerContainerBg)
                    .padding(24.dp),
                contentAlignment = Alignment.Center
            ) {
                Text(text = currentState.message, color = TextWhite)
            }
        }
        is MapUiState.Success -> {
            MapContent(
                state = currentState,
                currentRoute = currentRoute,
                onNavigate = onNavigateToRoute,
                onCategorySelect = viewModel::filterCategory,
                modifier = modifier
            )
        }
    }
}

@Composable
private fun MapContent(
    state: MapUiState.Success,
    currentRoute: String,
    onNavigate: (String) -> Unit,
    onCategorySelect: (String) -> Unit,
    modifier: Modifier = Modifier
) {
    val categories = listOf("All", "Petrol Pump", "Workshop", "Tyre Shop", "Car Wash", "Battery")
    val context = LocalContext.current

    Box(
        modifier = modifier
            .fillMaxSize()
            .background(LowerContainerBg)
    ) {
        // LAYER 1: Upper hero visual with dark vignette
        Box(
            modifier = Modifier
                .fillMaxWidth()
                .fillMaxHeight(0.38f)
        ) {
            Image(
                painter = painterResource(id = R.drawable.car_display),
                contentDescription = null,
                modifier = Modifier.fillMaxSize(),
                contentScale = ContentScale.Crop
            )

            Box(
                modifier = Modifier
                    .fillMaxSize()
                    .background(
                        Brush.verticalGradient(
                            colors = listOf(
                                Color.Black.copy(alpha = 0.85f),
                                Color.Black.copy(alpha = 0.50f),
                                Color.Transparent
                            )
                        )
                    )
            )

            Column(
                modifier = Modifier
                    .fillMaxWidth()
                    .statusBarsPadding()
                    .padding(horizontal = 24.dp, vertical = 12.dp)
            ) {
                Text(
                    text = "Nearby Auto Services",
                    fontSize = 22.sp,
                    fontFamily = PoppinsHeading,
                    fontWeight = FontWeight.Bold,
                    color = Color.White
                )
                Text(
                    text = "Location: ${state.userLocationName} (GPS Active)",
                    fontSize = 13.sp,
                    fontFamily = InterBody,
                    color = EmeraldPrimary
                )
            }
        }

        // LAYER 2: Overlapping #2B2D42 Container
        Column(
            modifier = Modifier.fillMaxSize()
        ) {
            Spacer(modifier = Modifier.fillMaxHeight(0.32f))

            Surface(
                modifier = Modifier
                    .fillMaxWidth()
                    .weight(1f),
                shape = RoundedCornerShape(
                    topStart = CardPanelCornerRadius,
                    topEnd = CardPanelCornerRadius
                ),
                color = LowerContainerBg
            ) {
                Column(
                    modifier = Modifier
                        .fillMaxSize()
                        .padding(top = 22.dp)
                        .navigationBarsPadding()
                ) {
                    // Category Pills Horizontal Row
                    Row(
                        modifier = Modifier
                            .fillMaxWidth()
                            .padding(horizontal = 24.dp)
                            .horizontalScroll(rememberScrollState()),
                        horizontalArrangement = Arrangement.spacedBy(8.dp)
                    ) {
                        categories.forEach { cat ->
                            val isSelected = state.selectedCategory.equals(cat, ignoreCase = true)
                            Box(
                                modifier = Modifier
                                    .height(34.dp)
                                    .clip(RoundedCornerShape(17.dp))
                                    .background(if (isSelected) Color(0xFF163323) else DriftSurfaceCard)
                                    .border(
                                        1.dp,
                                        if (isSelected) Color(0xFF224E33) else DriftSurfaceCardBorder,
                                        RoundedCornerShape(17.dp)
                                    )
                                    .clickable { onCategorySelect(cat) }
                                    .padding(horizontal = 14.dp),
                                contentAlignment = Alignment.Center
                            ) {
                                Text(
                                    text = cat,
                                    fontSize = 12.sp,
                                    fontFamily = InterBody,
                                    fontWeight = if (isSelected) FontWeight.Bold else FontWeight.Medium,
                                    color = if (isSelected) Color(0xFF2ECC71) else Color(0xFF94A39B)
                                )
                            }
                        }
                    }

                    Spacer(modifier = Modifier.height(18.dp))

                    // Verified Nearby Stations List
                    LazyColumn(
                        modifier = Modifier
                            .fillMaxWidth()
                            .weight(1f)
                            .padding(horizontal = 24.dp),
                        contentPadding = PaddingValues(bottom = 90.dp),
                        verticalArrangement = Arrangement.spacedBy(12.dp)
                    ) {
                        items(state.places, key = { it.id }) { place ->
                            NearbyPlaceCard(
                                place = place,
                                onDirections = {
                                    val gmmIntentUri = Uri.parse("geo:0,0?q=${Uri.encode(place.name + " " + place.address)}")
                                    val mapIntent = Intent(Intent.ACTION_VIEW, gmmIntentUri)
                                    mapIntent.setPackage("com.google.android.apps.maps")
                                    if (mapIntent.resolveActivity(context.packageManager) != null) {
                                        context.startActivity(mapIntent)
                                    } else {
                                        context.startActivity(Intent(Intent.ACTION_VIEW, gmmIntentUri))
                                    }
                                },
                                onCall = {
                                    val callIntent = Intent(Intent.ACTION_DIAL, Uri.parse("tel:${place.phoneNumber}"))
                                    context.startActivity(callIntent)
                                }
                            )
                        }
                    }
                }
            }
        }
    }
}

@Composable
private fun NearbyPlaceCard(
    place: NearbyPlace,
    onDirections: () -> Unit,
    onCall: () -> Unit
) {
    Box(
        modifier = Modifier
            .fillMaxWidth()
            .clip(RoundedCornerShape(18.dp))
            .background(DriftSurfaceCard)
            .border(1.dp, DriftSurfaceCardBorder, RoundedCornerShape(18.dp))
            .padding(16.dp)
    ) {
        Column(modifier = Modifier.fillMaxWidth()) {
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically
            ) {
                // Category Tag
                Box(
                    modifier = Modifier
                        .clip(RoundedCornerShape(8.dp))
                        .background(Color(0xFF11261B))
                        .border(1.dp, Color(0xFF1A432C), RoundedCornerShape(8.dp))
                        .padding(horizontal = 8.dp, vertical = 2.dp)
                ) {
                    Text(
                        text = place.category,
                        fontSize = 10.sp,
                        fontFamily = InterBody,
                        fontWeight = FontWeight.Bold,
                        color = Color(0xFF34D37A)
                    )
                }

                // Distance Badge
                Text(
                    text = "${place.distanceKm} km away",
                    fontSize = 11.sp,
                    fontFamily = InterBody,
                    fontWeight = FontWeight.SemiBold,
                    color = EmeraldPrimary
                )
            }

            Spacer(modifier = Modifier.height(8.dp))

            // Place Name
            Text(
                text = place.name,
                fontSize = 15.sp,
                fontFamily = PoppinsHeading,
                fontWeight = FontWeight.Bold,
                color = Color.White,
                maxLines = 1,
                overflow = TextOverflow.Ellipsis
            )

            Spacer(modifier = Modifier.height(2.dp))

            // Address & Rating
            Row(verticalAlignment = Alignment.CenterVertically) {
                Icon(
                    imageVector = Icons.Default.Star,
                    contentDescription = null,
                    modifier = Modifier.size(13.dp),
                    tint = Color(0xFFF59E0B)
                )
                Spacer(modifier = Modifier.width(3.dp))
                Text(
                    text = "${place.rating}",
                    fontSize = 11.sp,
                    fontFamily = InterBody,
                    fontWeight = FontWeight.Bold,
                    color = Color.White
                )
                Spacer(modifier = Modifier.width(6.dp))
                Text(
                    text = "• ${place.address}",
                    fontSize = 11.sp,
                    fontFamily = InterBody,
                    color = TextSecondary,
                    maxLines = 1,
                    overflow = TextOverflow.Ellipsis
                )
            }

            Spacer(modifier = Modifier.height(10.dp))

            // Quick Actions: Get Directions & Call
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.spacedBy(8.dp)
            ) {
                Box(
                    modifier = Modifier
                        .weight(1f)
                        .height(34.dp)
                        .clip(RoundedCornerShape(17.dp))
                        .background(EmeraldPrimary)
                        .clickable { onDirections() },
                    contentAlignment = Alignment.Center
                ) {
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        Icon(
                            imageVector = Icons.Default.NearMe,
                            contentDescription = null,
                            modifier = Modifier.size(14.dp),
                            tint = TextDark
                        )
                        Spacer(modifier = Modifier.width(4.dp))
                        Text(
                            text = "Directions",
                            fontSize = 11.sp,
                            fontWeight = FontWeight.Bold,
                            color = TextDark
                        )
                    }
                }

                Box(
                    modifier = Modifier
                        .weight(0.7f)
                        .height(34.dp)
                        .clip(RoundedCornerShape(17.dp))
                        .background(DriftSurfaceElevated)
                        .border(1.dp, DriftSurfaceElevatedBorder, RoundedCornerShape(17.dp))
                        .clickable { onCall() },
                    contentAlignment = Alignment.Center
                ) {
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        Icon(
                            imageVector = Icons.Default.Call,
                            contentDescription = null,
                            modifier = Modifier.size(14.dp),
                            tint = Color.White
                        )
                        Spacer(modifier = Modifier.width(4.dp))
                        Text(
                            text = "Call",
                            fontSize = 11.sp,
                            fontWeight = FontWeight.Bold,
                            color = Color.White
                        )
                    }
                }
            }
        }
    }
}

