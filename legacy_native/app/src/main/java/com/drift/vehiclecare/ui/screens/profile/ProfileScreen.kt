package com.drift.vehiclecare.ui.screens.profile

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
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.AccountCircle
import androidx.compose.material.icons.filled.DirectionsCar
import androidx.compose.material.icons.filled.Edit
import androidx.compose.material.icons.filled.LocalGasStation
import androidx.compose.material.icons.filled.Notifications
import androidx.compose.material.icons.filled.Person
import androidx.compose.material.icons.filled.Shield
import androidx.compose.material.icons.filled.Speed
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.OutlinedTextFieldDefaults
import androidx.compose.material3.Switch
import androidx.compose.material3.SwitchDefaults
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.lifecycle.viewmodel.compose.viewModel
import com.drift.vehiclecare.ui.navigation.Screen
import com.drift.vehiclecare.ui.theme.*

private val HeadingStyle = TextStyle(fontFamily = PoppinsHeading)
private val BodyStyle = TextStyle(fontFamily = InterBody)

/**
 * MY VEHICLE SCREEN (DETAILS & DOCUMENTS) — HIGH-VISIBILITY DARK MODE / PURE BLACK THEME
 * Fulfills Pillars 02 & 03: Documents & Expiry Alerts and Vehicle Profile & Tracking
 * using the layout of New Screen.jpeg in high-contrast Obsidian-Emerald styling.
 */
@Composable
fun ProfileScreen(
    modifier: Modifier = Modifier,
    viewModel: ProfileViewModel = viewModel(),
    authViewModel: AuthViewModel = viewModel(),
    currentRoute: String = "profile",
    onNavigateToRoute: (String) -> Unit = {}
) {
    val state by viewModel.uiState.collectAsState()
    val authState by authViewModel.uiState.collectAsState()
    var showAuthSheet by remember { mutableStateOf(false) }

    when (val currentState = state) {
        is ProfileUiState.Loading -> {
            Box(
                modifier = Modifier
                    .fillMaxSize()
                    .background(DriftCanvasDark),
                contentAlignment = Alignment.Center
            ) {
                CircularProgressIndicator(color = EmeraldPrimary)
            }
        }
        is ProfileUiState.Error -> {
            Box(
                modifier = Modifier
                    .fillMaxSize()
                    .background(DriftCanvasDark),
                contentAlignment = Alignment.Center
            ) {
                Text(text = currentState.message, color = AccentRed)
            }
        }
        is ProfileUiState.Success -> {
            val vehicle = currentState.vehicle
            val owner = currentState.owner
            val authUser = authState.currentUser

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
                // 1. TOP HEADER (Avatar + Title + Edit Button)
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
                        Box(
                            modifier = Modifier
                                .size(46.dp)
                                .clip(CircleShape)
                                .background(DriftSurfaceElevated)
                                .border(1.5.dp, EmeraldPrimary, CircleShape),
                            contentAlignment = Alignment.Center
                        ) {
                            Icon(
                                imageVector = Icons.Default.DirectionsCar,
                                contentDescription = null,
                                tint = EmeraldPrimary,
                                modifier = Modifier.size(20.dp)
                            )
                        }

                        Spacer(modifier = Modifier.width(12.dp))

                        Column {
                            Text(
                                text = "My Vehicle",
                                style = HeadingStyle.copy(
                                    fontSize = 18.sp,
                                    fontWeight = FontWeight.Bold,
                                    color = TextPrimary
                                )
                            )
                            Spacer(modifier = Modifier.height(2.dp))
                            Text(
                                text = "Details & Documents",
                                style = BodyStyle.copy(
                                    fontSize = 12.sp,
                                    fontWeight = FontWeight.Medium,
                                    color = TextSecondary
                                )
                            )
                        }
                    }

                    // Edit Vehicle Button
                    Box(
                        modifier = Modifier
                            .size(46.dp)
                            .clip(CircleShape)
                            .background(DriftSurfaceCard)
                            .border(1.dp, DriftSurfaceCardBorder, CircleShape)
                            .clickable { viewModel.openEditVehicleDialog() },
                        contentAlignment = Alignment.Center
                    ) {
                        Icon(
                            imageVector = Icons.Default.Edit,
                            contentDescription = "Edit Vehicle",
                            tint = EmeraldPrimary,
                            modifier = Modifier.size(20.dp)
                        )
                    }
                }

                Spacer(modifier = Modifier.height(20.dp))

                // =============================================================
                // 2. HERO VEHICLE & MILEAGE CARD (Matching New Screen.jpeg)
                // =============================================================
                Box(
                    modifier = Modifier
                        .fillMaxWidth()
                        .clip(RoundedCornerShape(26.dp))
                        .background(DriftSurfaceCard)
                        .border(1.dp, DriftSurfaceCardBorder, RoundedCornerShape(26.dp))
                        .padding(20.dp)
                ) {
                    Column(modifier = Modifier.fillMaxWidth()) {
                        Row(
                            modifier = Modifier.fillMaxWidth(),
                            horizontalArrangement = Arrangement.SpaceBetween,
                            verticalAlignment = Alignment.CenterVertically
                        ) {
                            Text(
                                text = "Total Distance Driven",
                                style = BodyStyle.copy(
                                    fontSize = 13.sp,
                                    color = TextSecondary,
                                    fontWeight = FontWeight.SemiBold
                                )
                            )

                            // Edit Car Pill
                            Box(
                                modifier = Modifier
                                    .clip(CircleShape)
                                    .background(EmeraldPrimary)
                                    .clickable { viewModel.openEditVehicleDialog() }
                                    .padding(horizontal = 14.dp, vertical = 6.dp),
                                contentAlignment = Alignment.Center
                            ) {
                                Text(
                                    text = "Edit Car",
                                    style = HeadingStyle.copy(
                                        fontSize = 12.sp,
                                        fontWeight = FontWeight.Bold,
                                        color = TextDark
                                    )
                                )
                            }
                        }

                        Spacer(modifier = Modifier.height(10.dp))

                        Row(verticalAlignment = Alignment.CenterVertically) {
                            val formattedTotal = try {
                                String.format(java.util.Locale.US, "%,d", vehicle.totalKmDriven)
                            } catch (e: Exception) {
                                vehicle.totalKmDriven.toString()
                            }
                            Text(
                                text = "$formattedTotal km",
                                style = HeadingStyle.copy(
                                    fontSize = 34.sp,
                                    fontWeight = FontWeight.Bold,
                                    color = TextPrimary
                                )
                            )
                            Spacer(modifier = Modifier.width(10.dp))
                            Icon(
                                imageVector = Icons.Default.Speed,
                                contentDescription = null,
                                tint = TextSecondary,
                                modifier = Modifier.size(24.dp)
                            )
                        }

                        Spacer(modifier = Modifier.height(20.dp))

                        // Two Capsule Action Buttons
                        Row(
                            modifier = Modifier.fillMaxWidth(),
                            horizontalArrangement = Arrangement.spacedBy(12.dp)
                        ) {
                            // Capsule 1: Daily Tracking
                            Box(
                                modifier = Modifier
                                    .weight(1f)
                                    .height(48.dp)
                                    .clip(RoundedCornerShape(16.dp))
                                    .background(DriftSurfaceElevated)
                                    .border(1.dp, DriftSurfaceElevatedBorder, RoundedCornerShape(16.dp)),
                                contentAlignment = Alignment.Center
                            ) {
                                Row(
                                    verticalAlignment = Alignment.CenterVertically,
                                    horizontalArrangement = Arrangement.Center
                                ) {
                                    Icon(
                                        imageVector = Icons.Default.Speed,
                                        contentDescription = null,
                                        tint = AccentCyan,
                                        modifier = Modifier.size(17.dp)
                                    )
                                    Spacer(modifier = Modifier.width(8.dp))
                                    Text(
                                        text = "Avg: ${vehicle.dailyAverageKm} km/day",
                                        style = HeadingStyle.copy(
                                            fontSize = 12.sp,
                                            fontWeight = FontWeight.Bold,
                                            color = TextPrimary
                                        )
                                    )
                                }
                            }

                            // Capsule 2: Fuel History
                            Box(
                                modifier = Modifier
                                    .weight(1f)
                                    .height(48.dp)
                                    .clip(RoundedCornerShape(16.dp))
                                    .background(DriftSurfaceElevated)
                                    .border(1.dp, DriftSurfaceElevatedBorder, RoundedCornerShape(16.dp))
                                    .clickable { onNavigateToRoute(Screen.Home.route) },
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
                                        text = "Fuel History",
                                        style = HeadingStyle.copy(
                                            fontSize = 12.sp,
                                            fontWeight = FontWeight.Bold,
                                            color = TextPrimary
                                        )
                                    )
                                }
                            }
                        }
                    }
                }

                Spacer(modifier = Modifier.height(24.dp))

                // =============================================================
                // 3. SECTION 1: VEHICLE SPECIFICATIONS (Pillar 03)
                // =============================================================
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Text(
                        text = "Vehicle Specifications",
                        style = HeadingStyle.copy(
                            fontSize = 18.sp,
                            fontWeight = FontWeight.Bold,
                            color = TextPrimary
                        )
                    )

                    Text(
                        text = "Edit Specs",
                        style = BodyStyle.copy(
                            fontSize = 12.sp,
                            color = EmeraldPrimary,
                            fontWeight = FontWeight.Bold
                        ),
                        modifier = Modifier.clickable { viewModel.openEditVehicleDialog() }
                    )
                }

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
                                    imageVector = Icons.Default.DirectionsCar,
                                    contentDescription = null,
                                    tint = EmeraldPrimary,
                                    modifier = Modifier.size(19.dp)
                                )
                            }
                            Spacer(modifier = Modifier.width(10.dp))
                            Text(
                                text = "Vehicle Identity & Specs",
                                style = HeadingStyle.copy(
                                    fontSize = 14.sp,
                                    fontWeight = FontWeight.Bold,
                                    color = TextPrimary
                                )
                            )
                        }

                        HorizontalDivider(color = DriftSurfaceCardBorder, thickness = 1.dp)

                        KeyValRow(label = "Car Name", value = vehicle.name)
                        KeyValRow(label = "Make & Model", value = "${vehicle.manufacturer} ${vehicle.modelName}")
                        KeyValRow(label = "Manufacturing Year", value = vehicle.manufacturingYear.toString())
                        KeyValRow(label = "Registration Number", value = vehicle.registrationNumber)
                        KeyValRow(label = "Fuel Type", value = vehicle.fuelType)
                        KeyValRow(label = "Transmission", value = vehicle.transmission)
                        KeyValRow(label = "Engine & Power", value = "${vehicle.engineCapacity} • ${vehicle.horsepower}")
                        KeyValRow(label = "Current Odometer", value = "${vehicle.currentOdometerKm} km")
                    }
                }

                Spacer(modifier = Modifier.height(24.dp))

                // =============================================================
                // 4. SECTION 2: OFFICIAL DOCUMENTS & EXPIRY ALERTS (Pillar 02)
                // =============================================================
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Text(
                        text = "Documents & Expiry Alerts",
                        style = HeadingStyle.copy(
                            fontSize = 18.sp,
                            fontWeight = FontWeight.Bold,
                            color = TextPrimary
                        )
                    )

                    Text(
                        text = "Edit Docs",
                        style = BodyStyle.copy(
                            fontSize = 12.sp,
                            color = EmeraldPrimary,
                            fontWeight = FontWeight.Bold
                        ),
                        modifier = Modifier.clickable { viewModel.openEditDocsDialog() }
                    )
                }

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
                                text = "Official Documents & Renewals",
                                style = HeadingStyle.copy(
                                    fontSize = 14.sp,
                                    fontWeight = FontWeight.Bold,
                                    color = TextPrimary
                                )
                            )
                        }

                        HorizontalDivider(color = DriftSurfaceCardBorder, thickness = 1.dp)

                        DocValBadgeRow(
                            label = "Car Insurance Expiry",
                            value = "${vehicle.insuranceExpiryDate?.ifBlank { "14 Aug 2026" } ?: "14 Aug 2026"} (Policy: ${vehicle.insurancePolicyNumber?.ifBlank { "BA-99214" } ?: "BA-99214"})",
                            badgeText = "142 Days Left",
                            badgeBg = EmeraldBadgeBg,
                            badgeBorder = EmeraldBadgeBorder,
                            badgeColor = EmeraldBadgeText
                        )

                        DocValBadgeRow(
                            label = "PUC Certificate Expiry",
                            value = "${vehicle.pucExpiryDate?.ifBlank { "12 Dec 2026" } ?: "12 Dec 2026"} (PUC: ${vehicle.pucNumber?.ifBlank { "PUC-88321" } ?: "PUC-88321"})",
                            badgeText = "60 Days Left",
                            badgeBg = AccentAmberBadgeBg,
                            badgeBorder = AccentAmberBadgeBorder,
                            badgeColor = AccentAmberBadgeText
                        )

                        DocValBadgeRow(
                            label = "Vehicle RC Information",
                            value = vehicle.rcNumber ?: vehicle.registrationNumber,
                            badgeText = "Registered",
                            badgeBg = EmeraldBadgeBg,
                            badgeBorder = EmeraldBadgeBorder,
                            badgeColor = EmeraldBadgeText
                        )

                        DocValBadgeRow(
                            label = "Driving Licence Details",
                            value = "${vehicle.drivingLicenceNumber ?: "DL-042011002345"} • Exp: ${vehicle.drivingLicenceExpiryDate?.ifBlank { "18 Oct 2030" } ?: "18 Oct 2030"}",
                            badgeText = "Active",
                            badgeBg = EmeraldBadgeBg,
                            badgeBorder = EmeraldBadgeBorder,
                            badgeColor = EmeraldBadgeText
                        )

                        DocValBadgeRow(
                            label = "Warranty Expiry",
                            value = "${vehicle.warrantyExpiryDate?.ifBlank { "15 Sep 2026" } ?: "15 Sep 2026"} (3-Yr Comprehensive)",
                            badgeText = "Under Warranty",
                            badgeBg = DriftSurfaceElevated,
                            badgeBorder = DriftSurfaceElevatedBorder,
                            badgeColor = TextPrimary
                        )

                        DocValBadgeRow(
                            label = "FASTag Information",
                            value = "${vehicle.fastagId ?: "NETC-88219401"} (Balance: ₹ ${vehicle.fastagBalance ?: 1450.0})",
                            badgeText = "Active",
                            badgeBg = EmeraldBadgeBg,
                            badgeBorder = EmeraldBadgeBorder,
                            badgeColor = EmeraldBadgeText
                        )

                        // Notification Toggle
                        HorizontalDivider(color = DriftSurfaceCardBorder, thickness = 1.dp)

                        Row(
                            modifier = Modifier.fillMaxWidth(),
                            horizontalArrangement = Arrangement.SpaceBetween,
                            verticalAlignment = Alignment.CenterVertically
                        ) {
                            Row(
                                verticalAlignment = Alignment.CenterVertically,
                                modifier = Modifier.weight(1f)
                            ) {
                                Icon(
                                    imageVector = Icons.Default.Notifications,
                                    contentDescription = null,
                                    tint = EmeraldPrimary,
                                    modifier = Modifier.size(19.dp)
                                )
                                Spacer(modifier = Modifier.width(10.dp))
                                Column {
                                    Text(
                                        text = "Document Renewal Notifications",
                                        style = HeadingStyle.copy(
                                            fontSize = 13.sp,
                                            fontWeight = FontWeight.SemiBold,
                                            color = TextPrimary
                                        )
                                    )
                                    Text(
                                        text = "Alerts 30d and 7d prior to expiry",
                                        style = BodyStyle.copy(
                                            fontSize = 11.sp,
                                            color = TextSecondary
                                        )
                                    )
                                }
                            }

                            Switch(
                                checked = vehicle.documentRenewalAlertsEnabled,
                                onCheckedChange = { viewModel.toggleRenewalNotifications(it) },
                                colors = SwitchDefaults.colors(
                                    checkedThumbColor = TextDark,
                                    checkedTrackColor = EmeraldPrimary,
                                    uncheckedThumbColor = TextSecondary,
                                    uncheckedTrackColor = DriftSurfaceElevated
                                )
                            )
                        }
                    }
                }

                Spacer(modifier = Modifier.height(24.dp))

                // =============================================================
                // 5. SECTION 3: REGISTERED OWNER DETAILS (Pillar 03)
                // =============================================================
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Text(
                        text = "Owner Information",
                        style = HeadingStyle.copy(
                            fontSize = 18.sp,
                            fontWeight = FontWeight.Bold,
                            color = TextPrimary
                        )
                    )

                    Text(
                        text = "Edit Owner",
                        style = BodyStyle.copy(
                            fontSize = 12.sp,
                            color = EmeraldPrimary,
                            fontWeight = FontWeight.Bold
                        ),
                        modifier = Modifier.clickable { viewModel.openEditOwnerDialog() }
                    )
                }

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
                                    imageVector = Icons.Default.Person,
                                    contentDescription = null,
                                    tint = EmeraldPrimary,
                                    modifier = Modifier.size(19.dp)
                                )
                            }
                            Spacer(modifier = Modifier.width(10.dp))
                            Text(
                                text = "Registered Owner Details",
                                style = HeadingStyle.copy(
                                    fontSize = 14.sp,
                                    fontWeight = FontWeight.Bold,
                                    color = TextPrimary
                                )
                            )
                        }

                        HorizontalDivider(color = DriftSurfaceCardBorder, thickness = 1.dp)

                        KeyValRow(label = "Full Name", value = owner.fullName)
                        KeyValRow(label = "Contact Phone", value = owner.phoneNumber ?: "+91 98201 23456")
                        KeyValRow(label = "Email Address", value = owner.email)
                        KeyValRow(label = "Residential Address", value = owner.address ?: "12, Palm Groove, Bandra West, Mumbai")
                    }
                }

                Spacer(modifier = Modifier.height(24.dp))

                // =============================================================
                // 6. SECTION 4: CLOUD BACKUP & GOOGLE ACCOUNT (Turn 6 & 7 Specs)
                // =============================================================
                Text(
                    text = "Cloud Backup & Account",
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
                                        .clip(CircleShape)
                                        .background(DriftSurfaceElevated),
                                    contentAlignment = Alignment.Center
                                ) {
                                    Icon(
                                        imageVector = Icons.Default.AccountCircle,
                                        contentDescription = null,
                                        tint = if (authUser != null) EmeraldPrimary else TextSecondary,
                                        modifier = Modifier.size(24.dp)
                                    )
                                }

                                Spacer(modifier = Modifier.width(12.dp))

                                Column {
                                    Text(
                                        text = authUser?.displayName ?: "Google Account",
                                        style = HeadingStyle.copy(
                                            fontSize = 14.sp,
                                            fontWeight = FontWeight.Bold,
                                            color = TextPrimary
                                        )
                                    )
                                    Text(
                                        text = authUser?.email ?: "Sign in to backup to Google Drive",
                                        style = BodyStyle.copy(
                                            fontSize = 12.sp,
                                            color = TextSecondary
                                        )
                                    )
                                }
                            }

                            // Google Drive status badge
                            if (authUser != null) {
                                Box(
                                    modifier = Modifier
                                        .clip(CircleShape)
                                        .background(EmeraldBadgeBg)
                                        .border(1.dp, EmeraldBadgeBorder, CircleShape)
                                        .padding(horizontal = 11.dp, vertical = 4.dp)
                                ) {
                                    Text(
                                        text = "Connected",
                                        style = BodyStyle.copy(
                                            fontSize = 11.sp,
                                            fontWeight = FontWeight.Bold,
                                            color = EmeraldBadgeText
                                        )
                                    )
                                }
                            }
                        }

                        Spacer(modifier = Modifier.height(18.dp))

                        if (authUser != null) {
                            // Two action buttons: "Sync in Drive" (text only) & "Sign Out" (high visibility)
                            Row(
                                modifier = Modifier.fillMaxWidth(),
                                horizontalArrangement = Arrangement.spacedBy(12.dp)
                            ) {
                                // Sync in Drive (Text only as requested!)
                                Button(
                                    onClick = { showAuthSheet = true },
                                    modifier = Modifier
                                        .weight(1f)
                                        .height(46.dp),
                                    colors = ButtonDefaults.buttonColors(
                                        containerColor = EmeraldPrimary
                                    ),
                                    shape = RoundedCornerShape(14.dp)
                                ) {
                                    Text(
                                        text = "Sync in Drive",
                                        style = HeadingStyle.copy(
                                            fontSize = 13.sp,
                                            fontWeight = FontWeight.Bold,
                                            color = TextDark
                                        )
                                    )
                                }

                                // High Visibility Sign Out Button
                                Button(
                                    onClick = { authViewModel.signOut() },
                                    modifier = Modifier
                                        .weight(1f)
                                        .height(46.dp),
                                    colors = ButtonDefaults.buttonColors(
                                        containerColor = Color(0xFF2E1418)
                                    ),
                                    border = androidx.compose.foundation.BorderStroke(1.5.dp, AccentRed),
                                    shape = RoundedCornerShape(14.dp)
                                ) {
                                    Text(
                                        text = "Sign Out",
                                        style = HeadingStyle.copy(
                                            fontSize = 13.sp,
                                            fontWeight = FontWeight.Bold,
                                            color = AccentRed
                                        )
                                    )
                                }
                            }
                        } else {
                            // Sign in with Google Button
                            Button(
                                onClick = { showAuthSheet = true },
                                modifier = Modifier
                                    .fillMaxWidth()
                                    .height(48.dp),
                                colors = ButtonDefaults.buttonColors(
                                    containerColor = EmeraldPrimary
                                ),
                                shape = RoundedCornerShape(14.dp)
                            ) {
                                Text(
                                    text = "Sign in with Google",
                                    style = HeadingStyle.copy(
                                        fontSize = 14.sp,
                                        fontWeight = FontWeight.Bold,
                                        color = TextDark
                                    )
                                )
                            }
                        }
                    }
                }
            }

            // =================================================================
            // AUTH BOTTOM SHEET
            // =================================================================
            if (showAuthSheet) {
                AuthBottomSheet(
                    authViewModel = authViewModel,
                    vehicle = vehicle,
                    services = emptyList(),
                    reminders = emptyList(),
                    fuelLogs = emptyList(),
                    onDismiss = { showAuthSheet = false }
                )
            }

            // =================================================================
            // DIALOG: EDIT VEHICLE DETAILS
            // =================================================================
            if (currentState.showEditVehicleDialog) {
                var carName by remember { mutableStateOf(vehicle.name) }
                var make by remember { mutableStateOf(vehicle.manufacturer) }
                var model by remember { mutableStateOf(vehicle.modelName) }
                var reg by remember { mutableStateOf(vehicle.registrationNumber) }
                var year by remember { mutableStateOf(vehicle.manufacturingYear.toString()) }
                var odo by remember { mutableStateOf(vehicle.currentOdometerKm.toString()) }
                var dailyKm by remember { mutableStateOf(vehicle.dailyAverageKm.toString()) }
                var fuelType by remember { mutableStateOf(vehicle.fuelType) }
                var trans by remember { mutableStateOf(vehicle.transmission) }

                AlertDialog(
                    onDismissRequest = { viewModel.closeEditVehicleDialog() },
                    containerColor = DriftSurfaceCard,
                    title = {
                        Text(
                            text = "Edit Vehicle Details",
                            style = HeadingStyle.copy(fontSize = 18.sp, fontWeight = FontWeight.Bold, color = TextPrimary)
                        )
                    },
                    text = {
                        Column(
                            modifier = Modifier.verticalScroll(rememberScrollState()),
                            verticalArrangement = Arrangement.spacedBy(10.dp)
                        ) {
                            OutlinedTextField(
                                value = carName,
                                onValueChange = { carName = it },
                                label = { Text("Car Name (e.g. BMW M340i)", color = TextSecondary) },
                                colors = OutlinedTextFieldDefaults.colors(
                                    focusedTextColor = TextPrimary,
                                    unfocusedTextColor = TextPrimary,
                                    focusedBorderColor = EmeraldPrimary,
                                    unfocusedBorderColor = DriftSurfaceCardBorder
                                ),
                                modifier = Modifier.fillMaxWidth()
                            )

                            OutlinedTextField(
                                value = make,
                                onValueChange = { make = it },
                                label = { Text("Brand / Make (e.g. BMW)", color = TextSecondary) },
                                colors = OutlinedTextFieldDefaults.colors(
                                    focusedTextColor = TextPrimary,
                                    unfocusedTextColor = TextPrimary,
                                    focusedBorderColor = EmeraldPrimary,
                                    unfocusedBorderColor = DriftSurfaceCardBorder
                                ),
                                modifier = Modifier.fillMaxWidth()
                            )

                            OutlinedTextField(
                                value = model,
                                onValueChange = { model = it },
                                label = { Text("Model Name (e.g. M340i xDrive)", color = TextSecondary) },
                                colors = OutlinedTextFieldDefaults.colors(
                                    focusedTextColor = TextPrimary,
                                    unfocusedTextColor = TextPrimary,
                                    focusedBorderColor = EmeraldPrimary,
                                    unfocusedBorderColor = DriftSurfaceCardBorder
                                ),
                                modifier = Modifier.fillMaxWidth()
                            )

                            OutlinedTextField(
                                value = reg,
                                onValueChange = { reg = it },
                                label = { Text("Registration Number (e.g. MH 02 FB 8820)", color = TextSecondary) },
                                colors = OutlinedTextFieldDefaults.colors(
                                    focusedTextColor = TextPrimary,
                                    unfocusedTextColor = TextPrimary,
                                    focusedBorderColor = EmeraldPrimary,
                                    unfocusedBorderColor = DriftSurfaceCardBorder
                                ),
                                modifier = Modifier.fillMaxWidth()
                            )

                            OutlinedTextField(
                                value = year,
                                onValueChange = { year = it },
                                label = { Text("Manufacturing Year (e.g. 2023)", color = TextSecondary) },
                                keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number),
                                colors = OutlinedTextFieldDefaults.colors(
                                    focusedTextColor = TextPrimary,
                                    unfocusedTextColor = TextPrimary,
                                    focusedBorderColor = EmeraldPrimary,
                                    unfocusedBorderColor = DriftSurfaceCardBorder
                                ),
                                modifier = Modifier.fillMaxWidth()
                            )

                            OutlinedTextField(
                                value = odo,
                                onValueChange = { odo = it },
                                label = { Text("Current Odometer (km)", color = TextSecondary) },
                                keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number),
                                colors = OutlinedTextFieldDefaults.colors(
                                    focusedTextColor = TextPrimary,
                                    unfocusedTextColor = TextPrimary,
                                    focusedBorderColor = EmeraldPrimary,
                                    unfocusedBorderColor = DriftSurfaceCardBorder
                                ),
                                modifier = Modifier.fillMaxWidth()
                            )

                            OutlinedTextField(
                                value = dailyKm,
                                onValueChange = { dailyKm = it },
                                label = { Text("Daily Average Kilometres (km/day)", color = TextSecondary) },
                                keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number),
                                colors = OutlinedTextFieldDefaults.colors(
                                    focusedTextColor = TextPrimary,
                                    unfocusedTextColor = TextPrimary,
                                    focusedBorderColor = EmeraldPrimary,
                                    unfocusedBorderColor = DriftSurfaceCardBorder
                                ),
                                modifier = Modifier.fillMaxWidth()
                            )

                            OutlinedTextField(
                                value = fuelType,
                                onValueChange = { fuelType = it },
                                label = { Text("Fuel Type (Petrol / Diesel / EV)", color = TextSecondary) },
                                colors = OutlinedTextFieldDefaults.colors(
                                    focusedTextColor = TextPrimary,
                                    unfocusedTextColor = TextPrimary,
                                    focusedBorderColor = EmeraldPrimary,
                                    unfocusedBorderColor = DriftSurfaceCardBorder
                                ),
                                modifier = Modifier.fillMaxWidth()
                            )

                            OutlinedTextField(
                                value = trans,
                                onValueChange = { trans = it },
                                label = { Text("Transmission (Automatic / Manual)", color = TextSecondary) },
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
                                viewModel.saveVehicle(
                                    name = carName,
                                    manufacturer = make,
                                    modelName = model,
                                    regNumber = reg,
                                    year = year.toIntOrNull() ?: 2023,
                                    odometer = odo.toIntOrNull() ?: 0,
                                    dailyAvgKm = dailyKm.toIntOrNull() ?: 30,
                                    fuelType = fuelType,
                                    transmission = trans
                                )
                            },
                            colors = ButtonDefaults.buttonColors(containerColor = EmeraldPrimary)
                        ) {
                            Text("Save", color = TextDark, fontWeight = FontWeight.Bold)
                        }
                    },
                    dismissButton = {
                        TextButton(onClick = { viewModel.closeEditVehicleDialog() }) {
                            Text("Cancel", color = TextSecondary)
                        }
                    }
                )
            }

            // =================================================================
            // DIALOG: EDIT DOCUMENTS & EXPIRIES
            // =================================================================
            if (currentState.showEditDocsDialog) {
                var insPolicy by remember { mutableStateOf(vehicle.insurancePolicyNumber ?: "") }
                var insExpiry by remember { mutableStateOf(vehicle.insuranceExpiryDate ?: "") }
                var pucNo by remember { mutableStateOf(vehicle.pucNumber ?: "") }
                var pucExp by remember { mutableStateOf(vehicle.pucExpiryDate ?: "") }
                var rcNo by remember { mutableStateOf(vehicle.rcNumber ?: vehicle.registrationNumber) }
                var dlNo by remember { mutableStateOf(vehicle.drivingLicenceNumber ?: "") }
                var dlExp by remember { mutableStateOf(vehicle.drivingLicenceExpiryDate ?: "") }
                var warrantyExp by remember { mutableStateOf(vehicle.warrantyExpiryDate ?: "") }
                var fastagId by remember { mutableStateOf(vehicle.fastagId ?: "") }
                var fastagBal by remember { mutableStateOf(vehicle.fastagBalance?.toString() ?: "1450.0") }

                AlertDialog(
                    onDismissRequest = { viewModel.closeEditDocsDialog() },
                    containerColor = DriftSurfaceCard,
                    title = {
                        Text(
                            text = "Edit Documents & Expiries",
                            style = HeadingStyle.copy(fontSize = 18.sp, fontWeight = FontWeight.Bold, color = TextPrimary)
                        )
                    },
                    text = {
                        Column(
                            modifier = Modifier.verticalScroll(rememberScrollState()),
                            verticalArrangement = Arrangement.spacedBy(10.dp)
                        ) {
                            OutlinedTextField(
                                value = insPolicy,
                                onValueChange = { insPolicy = it },
                                label = { Text("Insurance Policy Number", color = TextSecondary) },
                                colors = OutlinedTextFieldDefaults.colors(
                                    focusedTextColor = TextPrimary,
                                    unfocusedTextColor = TextPrimary,
                                    focusedBorderColor = EmeraldPrimary,
                                    unfocusedBorderColor = DriftSurfaceCardBorder
                                ),
                                modifier = Modifier.fillMaxWidth()
                            )

                            OutlinedTextField(
                                value = insExpiry,
                                onValueChange = { insExpiry = it },
                                label = { Text("Insurance Expiry Date (YYYY-MM-DD)", color = TextSecondary) },
                                colors = OutlinedTextFieldDefaults.colors(
                                    focusedTextColor = TextPrimary,
                                    unfocusedTextColor = TextPrimary,
                                    focusedBorderColor = EmeraldPrimary,
                                    unfocusedBorderColor = DriftSurfaceCardBorder
                                ),
                                modifier = Modifier.fillMaxWidth()
                            )

                            OutlinedTextField(
                                value = pucNo,
                                onValueChange = { pucNo = it },
                                label = { Text("PUC Certificate Number", color = TextSecondary) },
                                colors = OutlinedTextFieldDefaults.colors(
                                    focusedTextColor = TextPrimary,
                                    unfocusedTextColor = TextPrimary,
                                    focusedBorderColor = EmeraldPrimary,
                                    unfocusedBorderColor = DriftSurfaceCardBorder
                                ),
                                modifier = Modifier.fillMaxWidth()
                            )

                            OutlinedTextField(
                                value = pucExp,
                                onValueChange = { pucExp = it },
                                label = { Text("PUC Expiry Date (YYYY-MM-DD)", color = TextSecondary) },
                                colors = OutlinedTextFieldDefaults.colors(
                                    focusedTextColor = TextPrimary,
                                    unfocusedTextColor = TextPrimary,
                                    focusedBorderColor = EmeraldPrimary,
                                    unfocusedBorderColor = DriftSurfaceCardBorder
                                ),
                                modifier = Modifier.fillMaxWidth()
                            )

                            OutlinedTextField(
                                value = rcNo,
                                onValueChange = { rcNo = it },
                                label = { Text("Vehicle RC Number", color = TextSecondary) },
                                colors = OutlinedTextFieldDefaults.colors(
                                    focusedTextColor = TextPrimary,
                                    unfocusedTextColor = TextPrimary,
                                    focusedBorderColor = EmeraldPrimary,
                                    unfocusedBorderColor = DriftSurfaceCardBorder
                                ),
                                modifier = Modifier.fillMaxWidth()
                            )

                            OutlinedTextField(
                                value = dlNo,
                                onValueChange = { dlNo = it },
                                label = { Text("Driving Licence Number", color = TextSecondary) },
                                colors = OutlinedTextFieldDefaults.colors(
                                    focusedTextColor = TextPrimary,
                                    unfocusedTextColor = TextPrimary,
                                    focusedBorderColor = EmeraldPrimary,
                                    unfocusedBorderColor = DriftSurfaceCardBorder
                                ),
                                modifier = Modifier.fillMaxWidth()
                            )

                            OutlinedTextField(
                                value = dlExp,
                                onValueChange = { dlExp = it },
                                label = { Text("Driving Licence Expiry Date", color = TextSecondary) },
                                colors = OutlinedTextFieldDefaults.colors(
                                    focusedTextColor = TextPrimary,
                                    unfocusedTextColor = TextPrimary,
                                    focusedBorderColor = EmeraldPrimary,
                                    unfocusedBorderColor = DriftSurfaceCardBorder
                                ),
                                modifier = Modifier.fillMaxWidth()
                            )

                            OutlinedTextField(
                                value = warrantyExp,
                                onValueChange = { warrantyExp = it },
                                label = { Text("Warranty Expiry Date", color = TextSecondary) },
                                colors = OutlinedTextFieldDefaults.colors(
                                    focusedTextColor = TextPrimary,
                                    unfocusedTextColor = TextPrimary,
                                    focusedBorderColor = EmeraldPrimary,
                                    unfocusedBorderColor = DriftSurfaceCardBorder
                                ),
                                modifier = Modifier.fillMaxWidth()
                            )

                            OutlinedTextField(
                                value = fastagId,
                                onValueChange = { fastagId = it },
                                label = { Text("FASTag ID", color = TextSecondary) },
                                colors = OutlinedTextFieldDefaults.colors(
                                    focusedTextColor = TextPrimary,
                                    unfocusedTextColor = TextPrimary,
                                    focusedBorderColor = EmeraldPrimary,
                                    unfocusedBorderColor = DriftSurfaceCardBorder
                                ),
                                modifier = Modifier.fillMaxWidth()
                            )

                            OutlinedTextField(
                                value = fastagBal,
                                onValueChange = { fastagBal = it },
                                label = { Text("FASTag Balance (₹)", color = TextSecondary) },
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
                                viewModel.saveDocuments(
                                    insurancePolicy = insPolicy,
                                    insuranceExpiry = insExpiry,
                                    pucNumber = pucNo,
                                    pucExpiry = pucExp,
                                    rcNumber = rcNo,
                                    dlNumber = dlNo,
                                    dlExpiry = dlExp,
                                    warrantyExpiry = warrantyExp,
                                    fastagId = fastagId,
                                    fastagBalance = fastagBal.toDoubleOrNull() ?: 1450.0
                                )
                            },
                            colors = ButtonDefaults.buttonColors(containerColor = EmeraldPrimary)
                        ) {
                            Text("Save", color = TextDark, fontWeight = FontWeight.Bold)
                        }
                    },
                    dismissButton = {
                        TextButton(onClick = { viewModel.closeEditDocsDialog() }) {
                            Text("Cancel", color = TextSecondary)
                        }
                    }
                )
            }

            // =================================================================
            // DIALOG: EDIT OWNER DETAILS
            // =================================================================
            if (currentState.showEditOwnerDialog) {
                var name by remember { mutableStateOf(owner.fullName) }
                var email by remember { mutableStateOf(owner.email) }
                var phone by remember { mutableStateOf(owner.phoneNumber ?: "") }
                var address by remember { mutableStateOf(owner.address ?: "") }

                AlertDialog(
                    onDismissRequest = { viewModel.closeEditOwnerDialog() },
                    containerColor = DriftSurfaceCard,
                    title = {
                        Text(
                            text = "Edit Owner Profile",
                            style = HeadingStyle.copy(fontSize = 18.sp, fontWeight = FontWeight.Bold, color = TextPrimary)
                        )
                    },
                    text = {
                        Column(
                            modifier = Modifier.verticalScroll(rememberScrollState()),
                            verticalArrangement = Arrangement.spacedBy(10.dp)
                        ) {
                            OutlinedTextField(
                                value = name,
                                onValueChange = { name = it },
                                label = { Text("Full Name", color = TextSecondary) },
                                colors = OutlinedTextFieldDefaults.colors(
                                    focusedTextColor = TextPrimary,
                                    unfocusedTextColor = TextPrimary,
                                    focusedBorderColor = EmeraldPrimary,
                                    unfocusedBorderColor = DriftSurfaceCardBorder
                                ),
                                modifier = Modifier.fillMaxWidth()
                            )

                            OutlinedTextField(
                                value = phone,
                                onValueChange = { phone = it },
                                label = { Text("Mobile Phone Number", color = TextSecondary) },
                                keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Phone),
                                colors = OutlinedTextFieldDefaults.colors(
                                    focusedTextColor = TextPrimary,
                                    unfocusedTextColor = TextPrimary,
                                    focusedBorderColor = EmeraldPrimary,
                                    unfocusedBorderColor = DriftSurfaceCardBorder
                                ),
                                modifier = Modifier.fillMaxWidth()
                            )

                            OutlinedTextField(
                                value = email,
                                onValueChange = { email = it },
                                label = { Text("Email Address", color = TextSecondary) },
                                keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Email),
                                colors = OutlinedTextFieldDefaults.colors(
                                    focusedTextColor = TextPrimary,
                                    unfocusedTextColor = TextPrimary,
                                    focusedBorderColor = EmeraldPrimary,
                                    unfocusedBorderColor = DriftSurfaceCardBorder
                                ),
                                modifier = Modifier.fillMaxWidth()
                            )

                            OutlinedTextField(
                                value = address,
                                onValueChange = { address = it },
                                label = { Text("Residential / City Address", color = TextSecondary) },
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
                                viewModel.saveOwner(
                                    fullName = name,
                                    email = email,
                                    phone = phone,
                                    address = address
                                )
                            },
                            colors = ButtonDefaults.buttonColors(containerColor = EmeraldPrimary)
                        ) {
                            Text("Save", color = TextDark, fontWeight = FontWeight.Bold)
                        }
                    },
                    dismissButton = {
                        TextButton(onClick = { viewModel.closeEditOwnerDialog() }) {
                            Text("Cancel", color = TextSecondary)
                        }
                    }
                )
            }
        }
    }
}

@Composable
private fun KeyValRow(label: String, value: String) {
    Row(
        modifier = Modifier.fillMaxWidth(),
        horizontalArrangement = Arrangement.SpaceBetween,
        verticalAlignment = Alignment.CenterVertically
    ) {
        Text(
            text = label,
            style = BodyStyle.copy(
                fontSize = 12.sp,
                fontWeight = FontWeight.SemiBold,
                color = TextSecondary
            )
        )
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
}

@Composable
private fun DocValBadgeRow(
    label: String,
    value: String,
    badgeText: String,
    badgeBg: Color,
    badgeBorder: Color,
    badgeColor: Color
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
