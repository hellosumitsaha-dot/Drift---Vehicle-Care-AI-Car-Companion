package com.drift.vehiclecare.ui.screens.home

import androidx.compose.animation.core.FastOutSlowInEasing
import androidx.compose.animation.core.tween
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.pager.HorizontalPager
import androidx.compose.foundation.pager.rememberPagerState
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.foundation.verticalScroll
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.painterResource
import coil.compose.AsyncImage
import kotlinx.coroutines.delay
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Add
import androidx.compose.material.icons.filled.Build
import androidx.compose.material.icons.filled.Check
import androidx.compose.material.icons.filled.CheckCircle
import androidx.compose.material.icons.filled.Description
import androidx.compose.material.icons.filled.FilterList
import androidx.compose.material.icons.filled.LocalGasStation
import androidx.compose.material.icons.filled.Notifications
import androidx.compose.material.icons.filled.Search
import androidx.compose.material.icons.filled.Shield
import androidx.compose.material.icons.filled.Speed
import androidx.compose.material.icons.filled.Warning
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.OutlinedTextFieldDefaults
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.lifecycle.viewmodel.compose.viewModel
import com.drift.vehiclecare.R
import com.drift.vehiclecare.data.model.FuelRecord
import com.drift.vehiclecare.data.model.Owner
import com.drift.vehiclecare.data.model.ServiceRecord
import com.drift.vehiclecare.data.model.Vehicle
import com.drift.vehiclecare.ui.navigation.Screen
import com.drift.vehiclecare.ui.theme.*

private val HeadingStyle = TextStyle(fontFamily = PoppinsHeading)
private val BodyStyle = TextStyle(fontFamily = InterBody)

/**
 * HOME SCREEN (OVERVIEW) — HIGH-VISIBILITY DARK MODE / PURE BLACK THEME
 * Designed following New Screen.jpeg in high-contrast AMOLED Obsidian-Emerald styling.
 */
@OptIn(androidx.compose.foundation.ExperimentalFoundationApi::class)
@Composable
fun HomeScreen(
    modifier: Modifier = Modifier,
    viewModel: HomeViewModel = viewModel(),
    onNavigateToRoute: (String) -> Unit = {}
) {
    val state by viewModel.uiState.collectAsState()

    var showOdometerDialog by remember { mutableStateOf(false) }
    var showQuickFuelDialog by remember { mutableStateOf(false) }
    var showQuickServiceDialog by remember { mutableStateOf(false) }

    when (val currentState = state) {
        is HomeUiState.Loading -> {
            Box(
                modifier = Modifier
                    .fillMaxSize()
                    .background(DriftCanvasDark),
                contentAlignment = Alignment.Center
            ) {
                CircularProgressIndicator(color = EmeraldPrimary)
            }
        }
        is HomeUiState.Error -> {
            Box(
                modifier = Modifier
                    .fillMaxSize()
                    .background(DriftCanvasDark),
                contentAlignment = Alignment.Center
            ) {
                Text(
                    text = currentState.message,
                    color = AccentRed,
                    style = BodyStyle
                )
            }
        }
        is HomeUiState.Success -> {
            val vehicle = currentState.vehicle
            val owner = currentState.owner

            val context = LocalContext.current
            val sliderImages: List<Any> = remember {
                val assetList = try {
                    context.assets.list("slider")?.sorted()?.map { "file:///android_asset/slider/$it" } ?: emptyList()
                } catch (e: Exception) {
                    emptyList()
                }
                if (assetList.isNotEmpty()) {
                    assetList
                } else {
                    listOf(
                        R.drawable.slider_1,
                        R.drawable.slider_2,
                        R.drawable.slider_3
                    )
                }
            }

            Column(
                modifier = modifier
                    .fillMaxSize()
                    .background(DriftCanvasDark)
                    .statusBarsPadding()
                    .verticalScroll(rememberScrollState())
                    .padding(horizontal = 20.dp)
                    .padding(bottom = 120.dp)
            ) {
                Spacer(modifier = Modifier.height(14.dp))

                // =============================================================
                // 1. TOP HEADER (Avatar + Greeting + Bell with Alert Badge)
                // =============================================================
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.SpaceBetween
                ) {
                    Row(
                        verticalAlignment = Alignment.CenterVertically,
                        modifier = Modifier.weight(1f)
                    ) {
                        // Avatar Circle
                        Box(
                            modifier = Modifier
                                .size(46.dp)
                                .clip(CircleShape)
                                .background(DriftSurfaceElevated)
                                .border(1.5.dp, EmeraldPrimary, CircleShape)
                                .clickable { onNavigateToRoute(Screen.Profile.route) },
                            contentAlignment = Alignment.Center
                        ) {
                            Text(
                                text = owner.fullName.firstOrNull()?.uppercase() ?: "V",
                                style = HeadingStyle.copy(
                                    fontSize = 18.sp,
                                    fontWeight = FontWeight.Bold,
                                    color = EmeraldPrimary
                                )
                            )
                        }

                        Spacer(modifier = Modifier.width(12.dp))

                        Column {
                            Text(
                                text = "Hello, ${owner.fullName.ifBlank { "Victor Vance" }}",
                                style = HeadingStyle.copy(
                                    fontSize = 18.sp,
                                    fontWeight = FontWeight.Bold,
                                    color = TextPrimary
                                )
                            )
                            Spacer(modifier = Modifier.height(2.dp))
                            Row(verticalAlignment = Alignment.CenterVertically) {
                                Text(
                                    text = "📍 ${vehicle.name} • ${vehicle.registrationNumber}",
                                    style = BodyStyle.copy(
                                        fontSize = 12.sp,
                                        fontWeight = FontWeight.Medium,
                                        color = TextSecondary
                                    ),
                                    maxLines = 1,
                                    overflow = TextOverflow.Ellipsis
                                )
                            }
                        }
                    }

                    // Notification Button with Alert Badge
                    Box(
                        modifier = Modifier
                            .size(46.dp)
                            .clip(CircleShape)
                            .background(DriftSurfaceCard)
                            .border(1.dp, DriftSurfaceCardBorder, CircleShape)
                            .clickable { onNavigateToRoute(Screen.Profile.route) },
                        contentAlignment = Alignment.Center
                    ) {
                        Icon(
                            imageVector = Icons.Default.Notifications,
                            contentDescription = "Alerts",
                            tint = TextPrimary,
                            modifier = Modifier.size(20.dp)
                        )
                        // Amber alert badge dot
                        Box(
                            modifier = Modifier
                                .align(Alignment.TopEnd)
                                .padding(top = 10.dp, end = 10.dp)
                                .size(8.dp)
                                .clip(CircleShape)
                                .background(AccentAmber)
                        )
                    }
                }

                Spacer(modifier = Modifier.height(20.dp))

                // =============================================================
                // 2. HERO IMAGE SLIDER (Showcase Carousel from slider_main)
                // =============================================================
                val pagerState = rememberPagerState(pageCount = { sliderImages.size })

                // Auto-sliding effect every 3.5 seconds
                LaunchedEffect(sliderImages.size) {
                    if (sliderImages.size > 1) {
                        while (true) {
                            delay(3500)
                            val nextPage = (pagerState.currentPage + 1) % sliderImages.size
                            pagerState.animateScrollToPage(
                                page = nextPage,
                                animationSpec = tween(durationMillis = 650, easing = FastOutSlowInEasing)
                            )
                        }
                    }
                }

                Box(
                    modifier = Modifier
                        .fillMaxWidth()
                        .height(210.dp)
                        .clip(RoundedCornerShape(26.dp))
                        .background(DriftSurfaceCard)
                        .border(1.dp, DriftSurfaceCardBorder, RoundedCornerShape(26.dp))
                ) {
                    HorizontalPager(
                        state = pagerState,
                        modifier = Modifier.fillMaxSize()
                    ) { page ->
                        Box(modifier = Modifier.fillMaxSize()) {
                            AsyncImage(
                                model = sliderImages[page],
                                contentDescription = "Car Slide ${page + 1}",
                                contentScale = ContentScale.Crop,
                                modifier = Modifier.fillMaxSize()
                            )

                            // Subtle bottom and top gradient overlay for contrast & readability
                            Box(
                                modifier = Modifier
                                    .fillMaxSize()
                                    .background(
                                        Brush.verticalGradient(
                                            colors = listOf(
                                                Color.Black.copy(alpha = 0.30f),
                                                Color.Transparent,
                                                Color.Black.copy(alpha = 0.78f)
                                            )
                                        )
                                    )
                            )
                        }
                    }

                    // Top Right: Badge showing current image index
                    Box(
                        modifier = Modifier
                            .align(Alignment.TopEnd)
                            .padding(14.dp)
                            .clip(CircleShape)
                            .background(Color.Black.copy(alpha = 0.60f))
                            .border(1.dp, Color.White.copy(alpha = 0.15f), CircleShape)
                            .padding(horizontal = 10.dp, vertical = 4.dp)
                    ) {
                        Text(
                            text = "${pagerState.currentPage + 1} / ${sliderImages.size}",
                            style = BodyStyle.copy(
                                fontSize = 11.sp,
                                fontWeight = FontWeight.Bold,
                                color = TextPrimary
                            )
                        )
                    }

                    // Bottom Overlay: Vehicle Title + Dynamic Dots Indicator
                    Row(
                        modifier = Modifier
                            .fillMaxWidth()
                            .align(Alignment.BottomCenter)
                            .padding(horizontal = 18.dp, vertical = 14.dp),
                        horizontalArrangement = Arrangement.SpaceBetween,
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Column {
                            Text(
                                text = vehicle.name.ifBlank { "BMW M340i xDrive" },
                                style = HeadingStyle.copy(
                                    fontSize = 15.sp,
                                    fontWeight = FontWeight.Bold,
                                    color = TextPrimary
                                )
                            )
                            Spacer(modifier = Modifier.height(2.dp))
                            Text(
                                text = "Track & Performance Edition",
                                style = BodyStyle.copy(
                                    fontSize = 11.sp,
                                    fontWeight = FontWeight.Medium,
                                    color = TextSecondary
                                )
                            )
                        }

                        // Frosted Indicator Dots
                        Row(
                            horizontalArrangement = Arrangement.spacedBy(6.dp),
                            verticalAlignment = Alignment.CenterVertically
                        ) {
                            repeat(sliderImages.size) { index ->
                                val isSelected = pagerState.currentPage == index
                                Box(
                                    modifier = Modifier
                                        .height(6.dp)
                                        .width(if (isSelected) 18.dp else 6.dp)
                                        .clip(CircleShape)
                                        .background(if (isSelected) EmeraldPrimary else Color.White.copy(alpha = 0.40f))
                                )
                            }
                        }
                    }
                }

                Spacer(modifier = Modifier.height(14.dp))

                // Bottom Row: Two Capsule Action Buttons
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.spacedBy(12.dp)
                ) {
                    // Button 1: Quick Service
                    Box(
                        modifier = Modifier
                            .weight(1f)
                            .height(48.dp)
                            .clip(RoundedCornerShape(16.dp))
                            .background(DriftSurfaceElevated)
                            .border(1.dp, DriftSurfaceElevatedBorder, RoundedCornerShape(16.dp))
                            .clickable { showQuickServiceDialog = true },
                        contentAlignment = Alignment.Center
                    ) {
                        Row(
                            verticalAlignment = Alignment.CenterVertically,
                            horizontalArrangement = Arrangement.Center
                        ) {
                            Icon(
                                imageVector = Icons.Default.Build,
                                contentDescription = null,
                                tint = EmeraldPrimary,
                                modifier = Modifier.size(17.dp)
                            )
                            Spacer(modifier = Modifier.width(8.dp))
                            Text(
                                text = "Log Service",
                                style = HeadingStyle.copy(
                                    fontSize = 13.sp,
                                    fontWeight = FontWeight.Bold,
                                    color = TextPrimary
                                )
                            )
                        }
                    }

                    // Button 2: Refill Fuel
                    Box(
                        modifier = Modifier
                            .weight(1f)
                            .height(48.dp)
                            .clip(RoundedCornerShape(16.dp))
                            .background(DriftSurfaceElevated)
                            .border(1.dp, DriftSurfaceElevatedBorder, RoundedCornerShape(16.dp))
                            .clickable { showQuickFuelDialog = true },
                        contentAlignment = Alignment.Center
                    ) {
                        Row(
                            verticalAlignment = Alignment.CenterVertically,
                            horizontalArrangement = Arrangement.Center
                        ) {
                            Icon(
                                imageVector = Icons.Default.LocalGasStation,
                                contentDescription = null,
                                tint = AccentAmber,
                                modifier = Modifier.size(17.dp)
                            )
                            Spacer(modifier = Modifier.width(8.dp))
                            Text(
                                text = "Refill Fuel",
                                style = HeadingStyle.copy(
                                    fontSize = 13.sp,
                                    fontWeight = FontWeight.Bold,
                                    color = TextPrimary
                                )
                            )
                        }
                    }
                }

                Spacer(modifier = Modifier.height(18.dp))

                // =============================================================
                // 3. SEARCH / QUICK ACTION BAR
                // =============================================================
                Row(
                    modifier = Modifier
                        .fillMaxWidth()
                        .height(50.dp)
                        .clip(CircleShape)
                        .background(DriftSurfaceCard)
                        .border(1.dp, DriftSurfaceCardBorder, CircleShape)
                        .padding(horizontal = 16.dp),
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.SpaceBetween
                ) {
                    Row(
                        verticalAlignment = Alignment.CenterVertically,
                        modifier = Modifier.weight(1f)
                    ) {
                        Icon(
                            imageVector = Icons.Default.Search,
                            contentDescription = "Search",
                            tint = TextSecondary,
                            modifier = Modifier.size(19.dp)
                        )
                        Spacer(modifier = Modifier.width(10.dp))
                        Text(
                            text = "Search service, docs or history...",
                            style = BodyStyle.copy(
                                fontSize = 13.sp,
                                fontWeight = FontWeight.Normal,
                                color = TextSecondary.copy(alpha = 0.85f)
                            )
                        )
                    }

                    Box(
                        modifier = Modifier
                            .size(36.dp)
                            .clip(CircleShape)
                            .background(DriftSurfaceElevated)
                            .border(1.dp, DriftSurfaceElevatedBorder, CircleShape),
                        contentAlignment = Alignment.Center
                    ) {
                        Icon(
                            imageVector = Icons.Default.FilterList,
                            contentDescription = "Filter",
                            tint = TextPrimary,
                            modifier = Modifier.size(17.dp)
                        )
                    }
                }

                Spacer(modifier = Modifier.height(24.dp))

                // =============================================================
                // 4. CURRENT STATUS / SERVICE TRACKER CARD (Matching "Current Tracking")
                // =============================================================
                Text(
                    text = "Vehicle Care Status",
                    style = HeadingStyle.copy(
                        fontSize = 18.sp,
                        fontWeight = FontWeight.Bold,
                        color = TextPrimary
                    )
                )

                Spacer(modifier = Modifier.height(12.dp))

                Box(
                    modifier = Modifier
                        .fillMaxWidth()
                        .clip(RoundedCornerShape(22.dp))
                        .background(DriftSurfaceCard)
                        .border(1.dp, DriftSurfaceCardBorder, RoundedCornerShape(22.dp))
                        .padding(18.dp)
                ) {
                    Column(modifier = Modifier.fillMaxWidth()) {
                        // Tracking ID & Status Pill
                        Row(
                            modifier = Modifier.fillMaxWidth(),
                            horizontalArrangement = Arrangement.SpaceBetween,
                            verticalAlignment = Alignment.CenterVertically
                        ) {
                            Text(
                                text = "Service ID: SRV-2026-08",
                                style = HeadingStyle.copy(
                                    fontSize = 14.sp,
                                    fontWeight = FontWeight.Bold,
                                    color = TextPrimary
                                )
                            )

                            // Status Pill
                            Box(
                                modifier = Modifier
                                    .clip(CircleShape)
                                    .background(EmeraldBadgeBg)
                                    .border(1.dp, EmeraldBadgeBorder, CircleShape)
                                    .padding(horizontal = 11.dp, vertical = 4.dp)
                            ) {
                                Text(
                                    text = "● All Optimal",
                                    style = BodyStyle.copy(
                                        fontSize = 11.sp,
                                        fontWeight = FontWeight.Bold,
                                        color = EmeraldBadgeText
                                    )
                                )
                            }
                        }

                        Spacer(modifier = Modifier.height(16.dp))

                        // From / To Information Row
                        Row(
                            modifier = Modifier.fillMaxWidth(),
                            horizontalArrangement = Arrangement.SpaceBetween
                        ) {
                            Column {
                                Text(
                                    text = "Last Serviced",
                                    style = BodyStyle.copy(
                                        fontSize = 11.sp,
                                        fontWeight = FontWeight.Medium,
                                        color = TextMuted
                                    )
                                )
                                Spacer(modifier = Modifier.height(2.dp))
                                Text(
                                    text = "${vehicle.lastOilChangeDate ?: "18 Jan 2026"} • 38k km",
                                    style = HeadingStyle.copy(
                                        fontSize = 13.sp,
                                        fontWeight = FontWeight.SemiBold,
                                        color = TextPrimary
                                    )
                                )
                            }

                            Column(horizontalAlignment = Alignment.End) {
                                Text(
                                    text = "Next Service Due",
                                    style = BodyStyle.copy(
                                        fontSize = 11.sp,
                                        fontWeight = FontWeight.SemiBold,
                                        color = TextSecondary
                                    )
                                )
                                Spacer(modifier = Modifier.height(2.dp))
                                Text(
                                    text = "25 Jul 2026 • 50k km",
                                    style = HeadingStyle.copy(
                                        fontSize = 13.sp,
                                        fontWeight = FontWeight.Bold,
                                        color = EmeraldPrimary
                                    )
                                )
                            }
                        }

                        Spacer(modifier = Modifier.height(18.dp))

                        // -----------------------------------------------------
                        // HORIZONTAL STEP PROGRESS TIMELINE (from New Screen.jpeg)
                        // -----------------------------------------------------
                        Row(
                            modifier = Modifier.fillMaxWidth(),
                            verticalAlignment = Alignment.CenterVertically
                        ) {
                            // Step 1: Checked
                            Box(
                                modifier = Modifier
                                    .size(24.dp)
                                    .clip(CircleShape)
                                    .background(EmeraldPrimary),
                                contentAlignment = Alignment.Center
                            ) {
                                Icon(
                                    imageVector = Icons.Default.Check,
                                    contentDescription = null,
                                    tint = TextDark,
                                    modifier = Modifier.size(15.dp)
                                )
                            }

                            // Active line
                            Box(
                                modifier = Modifier
                                    .weight(1f)
                                    .height(3.dp)
                                    .background(EmeraldPrimary)
                            )

                            // Step 2: Checked
                            Box(
                                modifier = Modifier
                                    .size(24.dp)
                                    .clip(CircleShape)
                                    .background(EmeraldPrimary),
                                contentAlignment = Alignment.Center
                            ) {
                                Icon(
                                    imageVector = Icons.Default.Check,
                                    contentDescription = null,
                                    tint = TextDark,
                                    modifier = Modifier.size(15.dp)
                                )
                            }

                            // Track line (High Visibility Border)
                            Box(
                                modifier = Modifier
                                    .weight(1f)
                                    .height(3.dp)
                                    .background(DriftSurfaceElevatedBorder)
                            )

                            // Step 3: Upcoming
                            Box(
                                modifier = Modifier
                                    .size(24.dp)
                                    .clip(CircleShape)
                                    .background(DriftSurfaceElevated)
                                    .border(1.5.dp, DriftSurfaceElevatedBorder, CircleShape)
                            )
                        }

                        Spacer(modifier = Modifier.height(8.dp))

                        // Step Labels
                        Row(
                            modifier = Modifier.fillMaxWidth(),
                            horizontalArrangement = Arrangement.SpaceBetween
                        ) {
                            Text(
                                text = "Tyres & Brakes\nOptimal",
                                style = BodyStyle.copy(fontSize = 11.sp, fontWeight = FontWeight.SemiBold, color = TextPrimary),
                                textAlign = TextAlign.Start
                            )
                            Text(
                                text = "Oil & Filters\nReplaced",
                                style = BodyStyle.copy(fontSize = 11.sp, fontWeight = FontWeight.SemiBold, color = TextPrimary),
                                textAlign = TextAlign.Center
                            )
                            Text(
                                text = "Major Service\n50,000 km",
                                style = BodyStyle.copy(fontSize = 11.sp, fontWeight = FontWeight.Medium, color = TextSecondary),
                                textAlign = TextAlign.End
                            )
                        }
                    }
                }

                Spacer(modifier = Modifier.height(24.dp))

                // =============================================================
                // 5. DOCUMENTS & EXPIRY ALERTS CARD (Matching "Delivery Details")
                // =============================================================
                Text(
                    text = "Documents & Expiry Alerts",
                    style = HeadingStyle.copy(
                        fontSize = 18.sp,
                        fontWeight = FontWeight.Bold,
                        color = TextPrimary
                    )
                )

                Spacer(modifier = Modifier.height(12.dp))

                Box(
                    modifier = Modifier
                        .fillMaxWidth()
                        .clip(RoundedCornerShape(22.dp))
                        .background(DriftSurfaceCard)
                        .border(1.dp, DriftSurfaceCardBorder, RoundedCornerShape(22.dp))
                        .padding(18.dp)
                ) {
                    Column(
                        modifier = Modifier.fillMaxWidth(),
                        verticalArrangement = Arrangement.spacedBy(14.dp)
                    ) {
                        // Card Header
                        Row(verticalAlignment = Alignment.CenterVertically) {
                            Box(
                                modifier = Modifier
                                    .size(34.dp)
                                    .clip(RoundedCornerShape(8.dp))
                                    .background(DriftSurfaceElevated)
                                    .border(1.dp, DriftSurfaceElevatedBorder, RoundedCornerShape(8.dp)),
                                contentAlignment = Alignment.Center
                            ) {
                                Icon(
                                    imageVector = Icons.Default.Shield,
                                    contentDescription = null,
                                    tint = EmeraldPrimary,
                                    modifier = Modifier.size(19.dp)
                                )
                            }
                            Spacer(modifier = Modifier.width(10.dp))
                            Text(
                                text = "Official Registrations & Expiries",
                                style = HeadingStyle.copy(
                                    fontSize = 14.sp,
                                    fontWeight = FontWeight.Bold,
                                    color = TextPrimary
                                )
                            )
                        }

                        HorizontalDivider(color = DriftSurfaceCardBorder, thickness = 1.dp)

                        // Key-Value Rows with High Contrast Badges
                        DocDetailRow(
                            label = "Car Insurance",
                            value = vehicle.insuranceExpiryDate?.ifBlank { "14 Aug 2026" } ?: "14 Aug 2026",
                            badgeText = "142 Days Left",
                            badgeColor = EmeraldBadgeText,
                            badgeBg = EmeraldBadgeBg,
                            badgeBorder = EmeraldBadgeBorder
                        )

                        DocDetailRow(
                            label = "PUC Certificate",
                            value = vehicle.pucExpiryDate?.ifBlank { "12 Dec 2026" } ?: "12 Dec 2026",
                            badgeText = "60 Days Left",
                            badgeColor = AccentAmberBadgeText,
                            badgeBg = AccentAmberBadgeBg,
                            badgeBorder = AccentAmberBadgeBorder
                        )

                        DocDetailRow(
                            label = "Vehicle RC",
                            value = vehicle.rcNumber ?: vehicle.registrationNumber,
                            badgeText = "Verified",
                            badgeColor = EmeraldBadgeText,
                            badgeBg = EmeraldBadgeBg,
                            badgeBorder = EmeraldBadgeBorder
                        )

                        DocDetailRow(
                            label = "Driving Licence",
                            value = vehicle.drivingLicenceNumber ?: "DL-042011002345",
                            badgeText = "Exp 2030",
                            badgeColor = TextPrimary,
                            badgeBg = DriftSurfaceElevated,
                            badgeBorder = DriftSurfaceElevatedBorder
                        )

                        DocDetailRow(
                            label = "FASTag Balance",
                            value = "₹ ${vehicle.fastagBalance ?: 1450.0}",
                            badgeText = "Active",
                            badgeColor = EmeraldBadgeText,
                            badgeBg = EmeraldBadgeBg,
                            badgeBorder = EmeraldBadgeBorder
                        )

                        // Alert Note Box (High Visibility)
                        Box(
                            modifier = Modifier
                                .fillMaxWidth()
                                .clip(RoundedCornerShape(14.dp))
                                .background(Color(0xFF2B1D0B))
                                .border(1.dp, Color(0xFF6E4A14), RoundedCornerShape(14.dp))
                                .padding(14.dp)
                        ) {
                            Row(verticalAlignment = Alignment.CenterVertically) {
                                Icon(
                                    imageVector = Icons.Default.Warning,
                                    contentDescription = null,
                                    tint = AccentAmber,
                                    modifier = Modifier.size(18.dp)
                                )
                                Spacer(modifier = Modifier.width(10.dp))
                                Text(
                                    text = "PUC Certificate renewal due in 60 days. Tap to set reminder.",
                                    style = BodyStyle.copy(
                                        fontSize = 12.sp,
                                        fontWeight = FontWeight.Medium,
                                        color = Color(0xFFFDE68A)
                                    )
                                )
                            }
                        }
                    }
                }

                Spacer(modifier = Modifier.height(24.dp))

                // =============================================================
                // 6. RECENT ACTIVITIES FEED (Matching Recent Activities from New Screen.jpeg)
                // =============================================================
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Text(
                        text = "Recent Activities",
                        style = HeadingStyle.copy(
                            fontSize = 18.sp,
                            fontWeight = FontWeight.Bold,
                            color = TextPrimary
                        )
                    )

                    Text(
                        text = "See all",
                        style = BodyStyle.copy(
                            fontSize = 12.sp,
                            color = EmeraldPrimary,
                            fontWeight = FontWeight.Bold
                        ),
                        modifier = Modifier.clickable { onNavigateToRoute(Screen.Services.route) }
                    )
                }

                Spacer(modifier = Modifier.height(12.dp))

                // Activity items
                if (currentState.recentServices.isNotEmpty()) {
                    currentState.recentServices.take(3).forEach { srv ->
                        ActivityFeedCard(
                            title = srv.title,
                            subtitle = "${srv.serviceDate} • ${srv.serviceCentreName}",
                            statusText = "Completed",
                            amountText = "₹ ${String.format(java.util.Locale.US, "%,.0f", srv.costAmount)}",
                            icon = Icons.Default.Build,
                            iconTint = EmeraldPrimary
                        )
                        Spacer(modifier = Modifier.height(10.dp))
                    }
                } else {
                    ActivityFeedCard(
                        title = "Full Synthetic Oil & Filter Replacement",
                        subtitle = "18 Jan 2026 • Infinity BMW Service Hub",
                        statusText = "Completed",
                        amountText = "₹ 4,200",
                        icon = Icons.Default.Build,
                        iconTint = EmeraldPrimary
                    )
                }

                if (currentState.recentFuel.isNotEmpty()) {
                    val fuel = currentState.recentFuel.first()
                    ActivityFeedCard(
                        title = "Fuel Refill • ${fuel.fuelStation}",
                        subtitle = "${fuel.fuelDate} • ${fuel.quantityLiters} L @ ₹${fuel.pricePerLiter}/L",
                        statusText = "Fuel Logged",
                        amountText = "₹ ${String.format(java.util.Locale.US, "%,.0f", fuel.amountPaid)}",
                        icon = Icons.Default.LocalGasStation,
                        iconTint = AccentAmber
                    )
                }
            }
        }
    }

    // =========================================================================
    // DIALOGS: Quick Odometer, Quick Fuel, Quick Service
    // =========================================================================
    if (showOdometerDialog) {
        var odoInput by remember { mutableStateOf("") }
        AlertDialog(
            onDismissRequest = { showOdometerDialog = false },
            containerColor = DriftSurfaceCard,
            title = {
                Text(
                    text = "Update Current Odometer",
                    style = HeadingStyle.copy(fontSize = 18.sp, fontWeight = FontWeight.Bold, color = TextPrimary)
                )
            },
            text = {
                OutlinedTextField(
                    value = odoInput,
                    onValueChange = { odoInput = it },
                    label = { Text("Odometer Reading (km)", color = TextSecondary) },
                    keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number),
                    colors = OutlinedTextFieldDefaults.colors(
                        focusedTextColor = TextPrimary,
                        unfocusedTextColor = TextPrimary,
                        focusedBorderColor = EmeraldPrimary,
                        unfocusedBorderColor = DriftSurfaceCardBorder
                    ),
                    modifier = Modifier.fillMaxWidth()
                )
            },
            confirmButton = {
                Button(
                    onClick = {
                        val km = odoInput.toIntOrNull()
                        if (km != null && km > 0) {
                            viewModel.updateOdometer(km)
                        }
                        showOdometerDialog = false
                    },
                    colors = ButtonDefaults.buttonColors(containerColor = EmeraldPrimary)
                ) {
                    Text("Save", color = TextDark, fontWeight = FontWeight.Bold)
                }
            },
            dismissButton = {
                TextButton(onClick = { showOdometerDialog = false }) {
                    Text("Cancel", color = TextSecondary)
                }
            }
        )
    }

    if (showQuickFuelDialog) {
        var litresInput by remember { mutableStateOf("") }
        var costInput by remember { mutableStateOf("") }
        var stationInput by remember { mutableStateOf("") }

        AlertDialog(
            onDismissRequest = { showQuickFuelDialog = false },
            containerColor = DriftSurfaceCard,
            title = {
                Text(
                    text = "Refill Fuel",
                    style = HeadingStyle.copy(fontSize = 18.sp, fontWeight = FontWeight.Bold, color = TextPrimary)
                )
            },
            text = {
                Column(verticalArrangement = Arrangement.spacedBy(10.dp)) {
                    OutlinedTextField(
                        value = litresInput,
                        onValueChange = { litresInput = it },
                        label = { Text("Fuel Quantity (Litres)", color = TextSecondary) },
                        keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Decimal),
                        colors = OutlinedTextFieldDefaults.colors(
                            focusedTextColor = TextPrimary,
                            unfocusedTextColor = TextPrimary,
                            focusedBorderColor = EmeraldPrimary,
                            unfocusedBorderColor = DriftSurfaceCardBorder
                        ),
                        modifier = Modifier.fillMaxWidth()
                    )
                    OutlinedTextField(
                        value = costInput,
                        onValueChange = { costInput = it },
                        label = { Text("Total Cost (₹)", color = TextSecondary) },
                        keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Decimal),
                        colors = OutlinedTextFieldDefaults.colors(
                            focusedTextColor = TextPrimary,
                            unfocusedTextColor = TextPrimary,
                            focusedBorderColor = EmeraldPrimary,
                            unfocusedBorderColor = DriftSurfaceCardBorder
                        ),
                        modifier = Modifier.fillMaxWidth()
                    )
                    OutlinedTextField(
                        value = stationInput,
                        onValueChange = { stationInput = it },
                        label = { Text("Fuel Station Name", color = TextSecondary) },
                        colors = OutlinedTextFieldDefaults.colors(
                            focusedTextColor = TextPrimary,
                            unfocusedTextColor = TextPrimary,
                            focusedBorderColor = EmeraldPrimary,
                            unfocusedBorderColor = DriftSurfaceCardBorder
                        ),
                        modifier = Modifier.fillMaxWidth()
                    )
                }
            },
            confirmButton = {
                Button(
                    onClick = {
                        val litres = litresInput.toDoubleOrNull() ?: 0.0
                        val cost = costInput.toDoubleOrNull() ?: 0.0
                        if (cost > 0) {
                            viewModel.quickLogFuel(litres, cost, stationInput)
                        }
                        showQuickFuelDialog = false
                    },
                    colors = ButtonDefaults.buttonColors(containerColor = EmeraldPrimary)
                ) {
                    Text("Add Refill", color = TextDark, fontWeight = FontWeight.Bold)
                }
            },
            dismissButton = {
                TextButton(onClick = { showQuickFuelDialog = false }) {
                    Text("Cancel", color = TextSecondary)
                }
            }
        )
    }

    if (showQuickServiceDialog) {
        var titleInput by remember { mutableStateOf("") }
        var costInput by remember { mutableStateOf("") }
        var categoryInput by remember { mutableStateOf("Routine") }

        AlertDialog(
            onDismissRequest = { showQuickServiceDialog = false },
            containerColor = DriftSurfaceCard,
            title = {
                Text(
                    text = "Log Maintenance Service",
                    style = HeadingStyle.copy(fontSize = 18.sp, fontWeight = FontWeight.Bold, color = TextPrimary)
                )
            },
            text = {
                Column(verticalArrangement = Arrangement.spacedBy(10.dp)) {
                    OutlinedTextField(
                        value = titleInput,
                        onValueChange = { titleInput = it },
                        label = { Text("Service Description", color = TextSecondary) },
                        colors = OutlinedTextFieldDefaults.colors(
                            focusedTextColor = TextPrimary,
                            unfocusedTextColor = TextPrimary,
                            focusedBorderColor = EmeraldPrimary,
                            unfocusedBorderColor = DriftSurfaceCardBorder
                        ),
                        modifier = Modifier.fillMaxWidth()
                    )
                    OutlinedTextField(
                        value = costInput,
                        onValueChange = { costInput = it },
                        label = { Text("Cost Amount (₹)", color = TextSecondary) },
                        keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Decimal),
                        colors = OutlinedTextFieldDefaults.colors(
                            focusedTextColor = TextPrimary,
                            unfocusedTextColor = TextPrimary,
                            focusedBorderColor = EmeraldPrimary,
                            unfocusedBorderColor = DriftSurfaceCardBorder
                        ),
                        modifier = Modifier.fillMaxWidth()
                    )
                }
            },
            confirmButton = {
                Button(
                    onClick = {
                        val cost = costInput.toDoubleOrNull() ?: 0.0
                        viewModel.quickLogService(titleInput, cost, categoryInput)
                        showQuickServiceDialog = false
                    },
                    colors = ButtonDefaults.buttonColors(containerColor = EmeraldPrimary)
                ) {
                    Text("Log Record", color = TextDark, fontWeight = FontWeight.Bold)
                }
            },
            dismissButton = {
                TextButton(onClick = { showQuickServiceDialog = false }) {
                    Text("Cancel", color = TextSecondary)
                }
            }
        )
    }
}

@Composable
private fun DocDetailRow(
    label: String,
    value: String,
    badgeText: String,
    badgeColor: Color,
    badgeBg: Color,
    badgeBorder: Color
) {
    Row(
        modifier = Modifier.fillMaxWidth(),
        horizontalArrangement = Arrangement.SpaceBetween,
        verticalAlignment = Alignment.CenterVertically
    ) {
        Column(modifier = Modifier.weight(1f)) {
            Text(
                text = label,
                style = BodyStyle.copy(
                    fontSize = 12.sp,
                    fontWeight = FontWeight.SemiBold,
                    color = TextSecondary
                )
            )
            Spacer(modifier = Modifier.height(2.dp))
            Text(
                text = value,
                style = HeadingStyle.copy(
                    fontSize = 13.sp,
                    fontWeight = FontWeight.Bold,
                    color = TextPrimary
                ),
                maxLines = 1,
                overflow = TextOverflow.Ellipsis
            )
        }

        Box(
            modifier = Modifier
                .clip(CircleShape)
                .background(badgeBg)
                .border(1.dp, badgeBorder, CircleShape)
                .padding(horizontal = 11.dp, vertical = 4.dp)
        ) {
            Text(
                text = badgeText,
                style = BodyStyle.copy(
                    fontSize = 11.sp,
                    fontWeight = FontWeight.Bold,
                    color = badgeColor
                )
            )
        }
    }
}

@Composable
private fun ActivityFeedCard(
    title: String,
    subtitle: String,
    statusText: String,
    amountText: String,
    icon: ImageVector,
    iconTint: Color
) {
    Box(
        modifier = Modifier
            .fillMaxWidth()
            .clip(RoundedCornerShape(18.dp))
            .background(DriftSurfaceCard)
            .border(1.dp, DriftSurfaceCardBorder, RoundedCornerShape(18.dp))
            .padding(14.dp)
    ) {
        Row(
            modifier = Modifier.fillMaxWidth(),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.SpaceBetween
        ) {
            Row(
                verticalAlignment = Alignment.CenterVertically,
                modifier = Modifier.weight(1f)
            ) {
                Box(
                    modifier = Modifier
                        .size(38.dp)
                        .clip(RoundedCornerShape(10.dp))
                        .background(DriftSurfaceElevated)
                        .border(1.dp, DriftSurfaceElevatedBorder, RoundedCornerShape(10.dp)),
                    contentAlignment = Alignment.Center
                ) {
                    Icon(
                        imageVector = icon,
                        contentDescription = null,
                        tint = iconTint,
                        modifier = Modifier.size(20.dp)
                    )
                }

                Spacer(modifier = Modifier.width(12.dp))

                Column {
                    Text(
                        text = title,
                        style = HeadingStyle.copy(
                            fontSize = 13.sp,
                            fontWeight = FontWeight.Bold,
                            color = TextPrimary
                        ),
                        maxLines = 1,
                        overflow = TextOverflow.Ellipsis
                    )
                    Spacer(modifier = Modifier.height(2.dp))
                    Text(
                        text = subtitle,
                        style = BodyStyle.copy(
                            fontSize = 11.sp,
                            fontWeight = FontWeight.Medium,
                            color = TextSecondary
                        ),
                        maxLines = 1,
                        overflow = TextOverflow.Ellipsis
                    )
                }
            }

            Column(horizontalAlignment = Alignment.End) {
                Text(
                    text = amountText,
                    style = HeadingStyle.copy(
                        fontSize = 14.sp,
                        fontWeight = FontWeight.Bold,
                        color = EmeraldPrimary
                    )
                )
                Spacer(modifier = Modifier.height(2.dp))
                Text(
                    text = statusText,
                    style = BodyStyle.copy(
                        fontSize = 11.sp,
                        fontWeight = FontWeight.Medium,
                        color = TextMuted
                    )
                )
            }
        }
    }
}
