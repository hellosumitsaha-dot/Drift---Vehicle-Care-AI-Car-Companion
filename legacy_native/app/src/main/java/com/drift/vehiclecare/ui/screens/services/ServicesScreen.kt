package com.drift.vehiclecare.ui.screens.services

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.horizontalScroll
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
import androidx.compose.material.icons.filled.Add
import androidx.compose.material.icons.filled.BatteryChargingFull
import androidx.compose.material.icons.filled.Build
import androidx.compose.material.icons.filled.Check
import androidx.compose.material.icons.filled.DateRange
import androidx.compose.material.icons.filled.DeleteOutline
import androidx.compose.material.icons.filled.DirectionsCar
import androidx.compose.material.icons.filled.Edit
import androidx.compose.material.icons.filled.LocalCarWash
import androidx.compose.material.icons.filled.Opacity
import androidx.compose.material.icons.filled.Shield
import androidx.compose.material.icons.filled.Speed
import androidx.compose.material.icons.automirrored.filled.RotateRight
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.OutlinedTextFieldDefaults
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
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.lifecycle.viewmodel.compose.viewModel
import com.drift.vehiclecare.data.model.ServiceRecord
import com.drift.vehiclecare.ui.navigation.Screen
import com.drift.vehiclecare.ui.theme.*

private val HeadingStyle = TextStyle(fontFamily = PoppinsHeading)
private val BodyStyle = TextStyle(fontFamily = InterBody)

/**
 * MAINTENANCE SCREEN (SERVICE & REPAIRS) — HIGH-VISIBILITY DARK MODE / PURE BLACK THEME
 * Fulfills Pillar 01: Vehicle Care & Maintenance in high-contrast Obsidian-Emerald styling.
 */
@Composable
fun ServicesScreen(
    modifier: Modifier = Modifier,
    viewModel: ServicesViewModel = viewModel(),
    currentRoute: String = "services",
    onNavigateToRoute: (String) -> Unit = {}
) {
    val state by viewModel.uiState.collectAsState()

    when (val currentState = state) {
        is ServicesUiState.Loading -> {
            Box(
                modifier = Modifier
                    .fillMaxSize()
                    .background(DriftCanvasDark),
                contentAlignment = Alignment.Center
            ) {
                CircularProgressIndicator(color = EmeraldPrimary)
            }
        }
        is ServicesUiState.Error -> {
            Box(
                modifier = Modifier
                    .fillMaxSize()
                    .background(DriftCanvasDark),
                contentAlignment = Alignment.Center
            ) {
                Text(text = currentState.message, color = AccentRed)
            }
        }
        is ServicesUiState.Success -> {
            val vehicle = currentState.vehicle
            val totalCost = currentState.totalCost
            val categories = listOf("All", "Routine", "Engine", "Tyres", "Brakes", "Wash")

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
                // 1. TOP HEADER (Avatar + Title + Add Button)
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
                                .border(1.5.dp, EmeraldPrimary, CircleShape)
                                .clickable { onNavigateToRoute(Screen.Profile.route) },
                            contentAlignment = Alignment.Center
                        ) {
                            Icon(
                                imageVector = Icons.Default.Build,
                                contentDescription = null,
                                tint = EmeraldPrimary,
                                modifier = Modifier.size(20.dp)
                            )
                        }

                        Spacer(modifier = Modifier.width(12.dp))

                        Column {
                            Text(
                                text = "Service & Repairs",
                                style = HeadingStyle.copy(
                                    fontSize = 18.sp,
                                    fontWeight = FontWeight.Bold,
                                    color = TextPrimary
                                )
                            )
                            Spacer(modifier = Modifier.height(2.dp))
                            Text(
                                text = "Vehicle Care & Maintenance Hub",
                                style = BodyStyle.copy(
                                    fontSize = 12.sp,
                                    fontWeight = FontWeight.Medium,
                                    color = TextSecondary
                                )
                            )
                        }
                    }

                    // Add Service Button
                    Box(
                        modifier = Modifier
                            .size(46.dp)
                            .clip(CircleShape)
                            .background(DriftSurfaceCard)
                            .border(1.dp, DriftSurfaceCardBorder, CircleShape)
                            .clickable { viewModel.openAddServiceDialog() },
                        contentAlignment = Alignment.Center
                    ) {
                        Icon(
                            imageVector = Icons.Default.Add,
                            contentDescription = "Add Service",
                            tint = EmeraldPrimary,
                            modifier = Modifier.size(22.dp)
                        )
                    }
                }

                Spacer(modifier = Modifier.height(20.dp))

                // =============================================================
                // 2. HERO SPEND CARD (Matching New Screen.jpeg)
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
                                text = "Total Maintenance Spend",
                                style = BodyStyle.copy(
                                    fontSize = 13.sp,
                                    color = TextSecondary,
                                    fontWeight = FontWeight.SemiBold
                                )
                            )

                            // Log Service Pill
                            Box(
                                modifier = Modifier
                                    .clip(CircleShape)
                                    .background(EmeraldPrimary)
                                    .clickable { viewModel.openAddServiceDialog() }
                                    .padding(horizontal = 14.dp, vertical = 6.dp),
                                contentAlignment = Alignment.Center
                            ) {
                                Text(
                                    text = "+ Log Service",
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
                            val formattedCost = try {
                                String.format(java.util.Locale.US, "%,.0f", totalCost)
                            } catch (e: Exception) {
                                totalCost.toString()
                            }
                            Text(
                                text = "₹ $formattedCost",
                                style = HeadingStyle.copy(
                                    fontSize = 34.sp,
                                    fontWeight = FontWeight.Bold,
                                    color = TextPrimary
                                )
                            )
                            Spacer(modifier = Modifier.width(10.dp))
                            Icon(
                                imageVector = Icons.Default.Build,
                                contentDescription = null,
                                tint = TextSecondary,
                                modifier = Modifier.size(22.dp)
                            )
                        }

                        Spacer(modifier = Modifier.height(20.dp))

                        // Two Capsule Action Buttons
                        Row(
                            modifier = Modifier.fillMaxWidth(),
                            horizontalArrangement = Arrangement.spacedBy(12.dp)
                        ) {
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
                                        imageVector = Icons.Default.DateRange,
                                        contentDescription = null,
                                        tint = AccentCyan,
                                        modifier = Modifier.size(17.dp)
                                    )
                                    Spacer(modifier = Modifier.width(8.dp))
                                    Text(
                                        text = "Reminders (${currentState.reminders.size})",
                                        style = HeadingStyle.copy(
                                            fontSize = 12.sp,
                                            fontWeight = FontWeight.Bold,
                                            color = TextPrimary
                                        )
                                    )
                                }
                            }

                            Box(
                                modifier = Modifier
                                    .weight(1f)
                                    .height(48.dp)
                                    .clip(RoundedCornerShape(16.dp))
                                    .background(DriftSurfaceElevated)
                                    .border(1.dp, DriftSurfaceElevatedBorder, RoundedCornerShape(16.dp))
                                    .clickable { viewModel.openDiagnosticsDialog() },
                                contentAlignment = Alignment.Center
                            ) {
                                Row(
                                    verticalAlignment = Alignment.CenterVertically,
                                    horizontalArrangement = Arrangement.Center
                                ) {
                                    Icon(
                                        imageVector = Icons.Default.Shield,
                                        contentDescription = null,
                                        tint = EmeraldPrimary,
                                        modifier = Modifier.size(17.dp)
                                    )
                                    Spacer(modifier = Modifier.width(8.dp))
                                    Text(
                                        text = "Free Serv. (${vehicle?.freeServicesRemaining ?: 2})",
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
                // 3. CAR HEALTH & DIAGNOSTICS SUITE (Pillar 01 Requirements)
                // =============================================================
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Text(
                        text = "Car Health & Diagnostics",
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
                        modifier = Modifier.clickable { viewModel.openDiagnosticsDialog() }
                    )
                }

                Spacer(modifier = Modifier.height(12.dp))

                // 2-Column Health Checks Grid
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.spacedBy(12.dp)
                ) {
                    // Diagnostic 1: Oil & Filter
                    HealthTile(
                        modifier = Modifier.weight(1f),
                        icon = Icons.Default.Opacity,
                        iconTint = AccentAmber,
                        title = "Oil & Filter",
                        status = vehicle?.oilCondition ?: "Good",
                        detail = "Due in 7,150 km"
                    )

                    // Diagnostic 2: Tyre Pressure
                    HealthTile(
                        modifier = Modifier.weight(1f),
                        icon = Icons.Default.Speed,
                        iconTint = AccentCyan,
                        title = "Tyre Pressure",
                        status = "${vehicle?.tyrePressureFrontPsi ?: 32} F / ${vehicle?.tyrePressureRearPsi ?: 35} R PSI",
                        detail = "All 4 Optimal"
                    )
                }

                Spacer(modifier = Modifier.height(12.dp))

                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.spacedBy(12.dp)
                ) {
                    // Diagnostic 3: Tyre Rotation
                    HealthTile(
                        modifier = Modifier.weight(1f),
                        icon = Icons.AutoMirrored.Filled.RotateRight,
                        iconTint = AccentPurple,
                        title = "Tyre Rotation",
                        status = "Due at 45k km",
                        detail = "Last: ${vehicle?.lastTyreRotationDate?.ifBlank { "10 Dec 2025" } ?: "10 Dec 2025"}"
                    )

                    // Diagnostic 4: Battery Health
                    HealthTile(
                        modifier = Modifier.weight(1f),
                        icon = Icons.Default.BatteryChargingFull,
                        iconTint = EmeraldPrimary,
                        title = "Battery Health",
                        status = "${vehicle?.batteryHealthPercent ?: 98}% • ${vehicle?.batteryVoltage ?: "12.6 V"}",
                        detail = "Optimal Health"
                    )
                }

                Spacer(modifier = Modifier.height(12.dp))

                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.spacedBy(12.dp)
                ) {
                    // Diagnostic 5: Car Wash
                    HealthTile(
                        modifier = Modifier.weight(1f),
                        icon = Icons.Default.LocalCarWash,
                        iconTint = AccentCyan,
                        title = "Car Wash",
                        status = "4 Days Ago",
                        detail = "Due Saturday"
                    )

                    // Diagnostic 6: Free Service / Warranty
                    HealthTile(
                        modifier = Modifier.weight(1f),
                        icon = Icons.Default.Shield,
                        iconTint = EmeraldPrimary,
                        title = "Free Services",
                        status = "${vehicle?.freeServicesRemaining ?: 2} Remaining",
                        detail = "Warranty: Sep 2026"
                    )
                }

                Spacer(modifier = Modifier.height(24.dp))

                // =============================================================
                // 4. ACTIVE SERVICE TRACKER CARD (Horizontal Step Progress)
                // =============================================================
                Text(
                    text = "Active Service Status",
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
                            horizontalArrangement = Arrangement.SpaceBetween,
                            verticalAlignment = Alignment.CenterVertically
                        ) {
                            Text(
                                text = "Service Cycle: SRV-2026-08",
                                style = HeadingStyle.copy(
                                    fontSize = 14.sp,
                                    fontWeight = FontWeight.Bold,
                                    color = TextPrimary
                                )
                            )

                            Box(
                                modifier = Modifier
                                    .clip(CircleShape)
                                    .background(EmeraldBadgeBg)
                                    .border(1.dp, EmeraldBadgeBorder, CircleShape)
                                    .padding(horizontal = 11.dp, vertical = 4.dp)
                            ) {
                                Text(
                                    text = "● In Progress",
                                    style = BodyStyle.copy(
                                        fontSize = 11.sp,
                                        fontWeight = FontWeight.Bold,
                                        color = EmeraldBadgeText
                                    )
                                )
                            }
                        }

                        Spacer(modifier = Modifier.height(16.dp))

                        // Horizontal Step Progress Timeline
                        Row(
                            modifier = Modifier.fillMaxWidth(),
                            verticalAlignment = Alignment.CenterVertically
                        ) {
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

                            Box(
                                modifier = Modifier
                                    .weight(1f)
                                    .height(3.dp)
                                    .background(EmeraldPrimary)
                            )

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

                            Box(
                                modifier = Modifier
                                    .weight(1f)
                                    .height(3.dp)
                                    .background(DriftSurfaceElevatedBorder)
                            )

                            Box(
                                modifier = Modifier
                                    .size(24.dp)
                                    .clip(CircleShape)
                                    .background(DriftSurfaceElevated)
                                    .border(1.5.dp, DriftSurfaceElevatedBorder, CircleShape)
                            )
                        }

                        Spacer(modifier = Modifier.height(8.dp))

                        Row(
                            modifier = Modifier.fillMaxWidth(),
                            horizontalArrangement = Arrangement.SpaceBetween
                        ) {
                            Text(
                                text = "Intake & Scan\nCompleted",
                                style = BodyStyle.copy(fontSize = 11.sp, fontWeight = FontWeight.SemiBold, color = TextPrimary),
                                textAlign = TextAlign.Start
                            )
                            Text(
                                text = "Oil & Filters\nReplaced",
                                style = BodyStyle.copy(fontSize = 11.sp, fontWeight = FontWeight.SemiBold, color = TextPrimary),
                                textAlign = TextAlign.Center
                            )
                            Text(
                                text = "Road Test\nPending",
                                style = BodyStyle.copy(fontSize = 11.sp, fontWeight = FontWeight.Medium, color = TextSecondary),
                                textAlign = TextAlign.End
                            )
                        }
                    }
                }

                Spacer(modifier = Modifier.height(24.dp))

                // =============================================================
                // 5. REPAIR & MAINTENANCE HISTORY LIST (Pillar 01)
                // =============================================================
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Text(
                        text = "Maintenance History",
                        style = HeadingStyle.copy(
                            fontSize = 18.sp,
                            fontWeight = FontWeight.Bold,
                            color = TextPrimary
                        )
                    )

                    Text(
                        text = "${currentState.services.size} Records",
                        style = BodyStyle.copy(
                            fontSize = 12.sp,
                            fontWeight = FontWeight.Medium,
                            color = TextSecondary
                        )
                    )
                }

                Spacer(modifier = Modifier.height(12.dp))

                // Category Filter Pills
                Row(
                    modifier = Modifier
                        .fillMaxWidth()
                        .horizontalScroll(rememberScrollState()),
                    horizontalArrangement = Arrangement.spacedBy(8.dp)
                ) {
                    categories.forEach { cat ->
                        val isSelected = currentState.selectedCategory.equals(cat, ignoreCase = true)
                        Box(
                            modifier = Modifier
                                .clip(CircleShape)
                                .background(if (isSelected) EmeraldPrimary else DriftSurfaceElevated)
                                .border(
                                    1.dp,
                                    if (isSelected) EmeraldPrimary else DriftSurfaceElevatedBorder,
                                    CircleShape
                                )
                                .clickable { viewModel.selectCategory(cat) }
                                .padding(horizontal = 14.dp, vertical = 7.dp)
                        ) {
                            Text(
                                text = cat,
                                style = HeadingStyle.copy(
                                    fontSize = 12.sp,
                                    fontWeight = if (isSelected) FontWeight.Bold else FontWeight.Medium,
                                    color = if (isSelected) TextDark else TextSecondary
                                )
                            )
                        }
                    }
                }

                Spacer(modifier = Modifier.height(14.dp))

                // Records List
                if (currentState.services.isEmpty()) {
                    Box(
                        modifier = Modifier
                            .fillMaxWidth()
                            .clip(RoundedCornerShape(18.dp))
                            .background(DriftSurfaceCard)
                            .border(1.dp, DriftSurfaceCardBorder, RoundedCornerShape(18.dp))
                            .padding(28.dp),
                        contentAlignment = Alignment.Center
                    ) {
                        Text(
                            text = "No service records found in this category.",
                            style = BodyStyle.copy(color = TextSecondary, fontSize = 13.sp)
                        )
                    }
                } else {
                    currentState.services.forEach { service ->
                        ServiceHistoryCard(
                            service = service,
                            onEdit = { viewModel.openEditServiceDialog(service) },
                            onDelete = { viewModel.deleteService(service.id) }
                        )
                        Spacer(modifier = Modifier.height(12.dp))
                    }
                }
            }

            // =================================================================
            // DIALOG: ADD / EDIT SERVICE RECORD
            // =================================================================
            if (currentState.showAddEditDialog) {
                var title by remember { mutableStateOf(currentState.editingService?.title ?: "") }
                var category by remember { mutableStateOf(currentState.editingService?.serviceCategory ?: "Routine") }
                var date by remember { mutableStateOf(currentState.editingService?.serviceDate ?: "18 Jan 2026") }
                var odo by remember { mutableStateOf(currentState.editingService?.odometerKm?.toString() ?: "42850") }
                var cost by remember { mutableStateOf(currentState.editingService?.costAmount?.toString() ?: "4200") }
                var centre by remember { mutableStateOf(currentState.editingService?.serviceCentreName ?: "Infinity BMW Service") }
                var notes by remember { mutableStateOf(currentState.editingService?.notes ?: "") }

                AlertDialog(
                    onDismissRequest = { viewModel.closeDialog() },
                    containerColor = DriftSurfaceCard,
                    title = {
                        Text(
                            text = if (currentState.editingService != null) "Edit Service Record" else "Log Service Record",
                            style = HeadingStyle.copy(fontSize = 18.sp, fontWeight = FontWeight.Bold, color = TextPrimary)
                        )
                    },
                    text = {
                        Column(
                            modifier = Modifier.verticalScroll(rememberScrollState()),
                            verticalArrangement = Arrangement.spacedBy(10.dp)
                        ) {
                            OutlinedTextField(
                                value = title,
                                onValueChange = { title = it },
                                label = { Text("Service Title", color = TextSecondary) },
                                colors = OutlinedTextFieldDefaults.colors(
                                    focusedTextColor = TextPrimary,
                                    unfocusedTextColor = TextPrimary,
                                    focusedBorderColor = EmeraldPrimary,
                                    unfocusedBorderColor = DriftSurfaceCardBorder
                                ),
                                modifier = Modifier.fillMaxWidth()
                            )

                            OutlinedTextField(
                                value = category,
                                onValueChange = { category = it },
                                label = { Text("Category (Routine / Engine / Tyres / Brakes)", color = TextSecondary) },
                                colors = OutlinedTextFieldDefaults.colors(
                                    focusedTextColor = TextPrimary,
                                    unfocusedTextColor = TextPrimary,
                                    focusedBorderColor = EmeraldPrimary,
                                    unfocusedBorderColor = DriftSurfaceCardBorder
                                ),
                                modifier = Modifier.fillMaxWidth()
                            )

                            OutlinedTextField(
                                value = cost,
                                onValueChange = { cost = it },
                                label = { Text("Cost (₹)", color = TextSecondary) },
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
                                value = odo,
                                onValueChange = { odo = it },
                                label = { Text("Odometer (km)", color = TextSecondary) },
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
                                value = centre,
                                onValueChange = { centre = it },
                                label = { Text("Service Centre Name", color = TextSecondary) },
                                colors = OutlinedTextFieldDefaults.colors(
                                    focusedTextColor = TextPrimary,
                                    unfocusedTextColor = TextPrimary,
                                    focusedBorderColor = EmeraldPrimary,
                                    unfocusedBorderColor = DriftSurfaceCardBorder
                                ),
                                modifier = Modifier.fillMaxWidth()
                            )

                            OutlinedTextField(
                                value = notes,
                                onValueChange = { notes = it },
                                label = { Text("Workshop Notes", color = TextSecondary) },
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
                                val costNum = cost.toDoubleOrNull() ?: 0.0
                                val odoNum = odo.toIntOrNull() ?: 0
                                viewModel.saveService(
                                    title = title,
                                    category = category,
                                    date = date,
                                    odometer = odoNum,
                                    cost = costNum,
                                    centre = centre,
                                    notes = notes
                                )
                            },
                            colors = ButtonDefaults.buttonColors(containerColor = EmeraldPrimary)
                        ) {
                            Text("Save", color = TextDark, fontWeight = FontWeight.Bold)
                        }
                    },
                    dismissButton = {
                        TextButton(onClick = { viewModel.closeDialog() }) {
                            Text("Cancel", color = TextSecondary)
                        }
                    }
                )
            }

            // =================================================================
            // DIALOG: EDIT HEALTH DIAGNOSTICS
            // =================================================================
            if (currentState.showDiagnosticsDialog) {
                var frontPsi by remember { mutableStateOf(vehicle?.tyrePressureFrontPsi?.toString() ?: "32") }
                var rearPsi by remember { mutableStateOf(vehicle?.tyrePressureRearPsi?.toString() ?: "35") }
                var batteryPct by remember { mutableStateOf(vehicle?.batteryHealthPercent?.toString() ?: "98") }
                var batteryV by remember { mutableStateOf(vehicle?.batteryVoltage ?: "12.6 V") }
                var oilCond by remember { mutableStateOf(vehicle?.oilCondition ?: "Good (Optimal)") }
                var freeServ by remember { mutableStateOf(vehicle?.freeServicesRemaining?.toString() ?: "2") }

                AlertDialog(
                    onDismissRequest = { viewModel.closeDiagnosticsDialog() },
                    containerColor = DriftSurfaceCard,
                    title = {
                        Text(
                            text = "Update Car Health Specs",
                            style = HeadingStyle.copy(fontSize = 18.sp, fontWeight = FontWeight.Bold, color = TextPrimary)
                        )
                    },
                    text = {
                        Column(
                            modifier = Modifier.verticalScroll(rememberScrollState()),
                            verticalArrangement = Arrangement.spacedBy(10.dp)
                        ) {
                            OutlinedTextField(
                                value = frontPsi,
                                onValueChange = { frontPsi = it },
                                label = { Text("Front Tyre PSI", color = TextSecondary) },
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
                                value = rearPsi,
                                onValueChange = { rearPsi = it },
                                label = { Text("Rear Tyre PSI", color = TextSecondary) },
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
                                value = batteryPct,
                                onValueChange = { batteryPct = it },
                                label = { Text("Battery Health %", color = TextSecondary) },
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
                                value = batteryV,
                                onValueChange = { batteryV = it },
                                label = { Text("Battery Voltage (e.g. 12.6 V)", color = TextSecondary) },
                                colors = OutlinedTextFieldDefaults.colors(
                                    focusedTextColor = TextPrimary,
                                    unfocusedTextColor = TextPrimary,
                                    focusedBorderColor = EmeraldPrimary,
                                    unfocusedBorderColor = DriftSurfaceCardBorder
                                ),
                                modifier = Modifier.fillMaxWidth()
                            )

                            OutlinedTextField(
                                value = freeServ,
                                onValueChange = { freeServ = it },
                                label = { Text("Free Services Remaining", color = TextSecondary) },
                                keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number),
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
                                viewModel.updateDiagnostics(
                                    frontPsi = frontPsi.toIntOrNull() ?: 32,
                                    rearPsi = rearPsi.toIntOrNull() ?: 35,
                                    batteryPercent = batteryPct.toIntOrNull() ?: 98,
                                    batteryVoltage = batteryV,
                                    oilCondition = oilCond,
                                    freeServices = freeServ.toIntOrNull() ?: 2
                                )
                            },
                            colors = ButtonDefaults.buttonColors(containerColor = EmeraldPrimary)
                        ) {
                            Text("Update", color = TextDark, fontWeight = FontWeight.Bold)
                        }
                    },
                    dismissButton = {
                        TextButton(onClick = { viewModel.closeDiagnosticsDialog() }) {
                            Text("Cancel", color = TextSecondary)
                        }
                    }
                )
            }
        }
    }
}

@Composable
private fun HealthTile(
    modifier: Modifier = Modifier,
    icon: ImageVector,
    iconTint: Color,
    title: String,
    status: String,
    detail: String
) {
    Box(
        modifier = modifier
            .clip(RoundedCornerShape(18.dp))
            .background(DriftSurfaceCard)
            .border(1.dp, DriftSurfaceCardBorder, RoundedCornerShape(18.dp))
            .padding(14.dp)
    ) {
        Column {
            Row(
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.SpaceBetween,
                modifier = Modifier.fillMaxWidth()
            ) {
                Box(
                    modifier = Modifier
                        .size(36.dp)
                        .clip(RoundedCornerShape(8.dp))
                        .background(DriftSurfaceElevated)
                        .border(1.dp, DriftSurfaceElevatedBorder, RoundedCornerShape(8.dp)),
                    contentAlignment = Alignment.Center
                ) {
                    Icon(
                        imageVector = icon,
                        contentDescription = null,
                        tint = iconTint,
                        modifier = Modifier.size(19.dp)
                    )
                }
            }

            Spacer(modifier = Modifier.height(10.dp))

            Text(
                text = title,
                style = BodyStyle.copy(
                    fontSize = 11.sp,
                    fontWeight = FontWeight.SemiBold,
                    color = TextSecondary
                )
            )

            Spacer(modifier = Modifier.height(3.dp))

            Text(
                text = status,
                style = HeadingStyle.copy(
                    fontSize = 14.sp,
                    fontWeight = FontWeight.Bold,
                    color = TextPrimary
                ),
                maxLines = 1,
                overflow = TextOverflow.Ellipsis
            )

            Spacer(modifier = Modifier.height(3.dp))

            Text(
                text = detail,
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
}

@Composable
private fun ServiceHistoryCard(
    service: ServiceRecord,
    onEdit: () -> Unit,
    onDelete: () -> Unit
) {
    Box(
        modifier = Modifier
            .fillMaxWidth()
            .clip(RoundedCornerShape(20.dp))
            .background(DriftSurfaceCard)
            .border(1.dp, DriftSurfaceCardBorder, RoundedCornerShape(20.dp))
            .padding(16.dp)
    ) {
        Column(modifier = Modifier.fillMaxWidth()) {
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically
            ) {
                // Category pill
                Box(
                    modifier = Modifier
                        .clip(CircleShape)
                        .background(DriftSurfaceElevated)
                        .border(1.dp, DriftSurfaceElevatedBorder, CircleShape)
                        .padding(horizontal = 10.dp, vertical = 4.dp)
                ) {
                    Text(
                        text = service.serviceCategory,
                        style = BodyStyle.copy(
                            fontSize = 11.sp,
                            fontWeight = FontWeight.Bold,
                            color = EmeraldPrimary
                        )
                    )
                }

                // Cost in emerald
                Text(
                    text = "₹ ${String.format(java.util.Locale.US, "%,.0f", service.costAmount)}",
                    style = HeadingStyle.copy(
                        fontSize = 15.sp,
                        fontWeight = FontWeight.Bold,
                        color = EmeraldPrimary
                    )
                )
            }

            Spacer(modifier = Modifier.height(10.dp))

            Text(
                text = service.title,
                style = HeadingStyle.copy(
                    fontSize = 14.sp,
                    fontWeight = FontWeight.Bold,
                    color = TextPrimary
                )
            )

            Spacer(modifier = Modifier.height(4.dp))

            Text(
                text = "${service.serviceDate} • ${service.serviceCentreName} • ${service.odometerKm} km",
                style = BodyStyle.copy(
                    fontSize = 12.sp,
                    fontWeight = FontWeight.Medium,
                    color = TextSecondary
                )
            )

            if (service.notes.isNotBlank()) {
                Spacer(modifier = Modifier.height(6.dp))
                Text(
                    text = service.notes,
                    style = BodyStyle.copy(
                        fontSize = 11.sp,
                        color = TextMuted
                    )
                )
            }

            Spacer(modifier = Modifier.height(10.dp))
            HorizontalDivider(color = DriftSurfaceCardBorder, thickness = 1.dp)
            Spacer(modifier = Modifier.height(8.dp))

            // Action buttons row: Edit & Delete
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.End,
                verticalAlignment = Alignment.CenterVertically
            ) {
                Row(
                    modifier = Modifier
                        .clip(CircleShape)
                        .clickable { onEdit() }
                        .padding(horizontal = 8.dp, vertical = 4.dp),
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Icon(
                        imageVector = Icons.Default.Edit,
                        contentDescription = "Edit",
                        tint = TextSecondary,
                        modifier = Modifier.size(15.dp)
                    )
                    Spacer(modifier = Modifier.width(4.dp))
                    Text(
                        text = "Edit",
                        style = BodyStyle.copy(fontSize = 11.sp, fontWeight = FontWeight.Medium, color = TextSecondary)
                    )
                }

                Spacer(modifier = Modifier.width(12.dp))

                Row(
                    modifier = Modifier
                        .clip(CircleShape)
                        .clickable { onDelete() }
                        .padding(horizontal = 8.dp, vertical = 4.dp),
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Icon(
                        imageVector = Icons.Default.DeleteOutline,
                        contentDescription = "Delete",
                        tint = AccentRed,
                        modifier = Modifier.size(15.dp)
                    )
                    Spacer(modifier = Modifier.width(4.dp))
                    Text(
                        text = "Delete",
                        style = BodyStyle.copy(fontSize = 11.sp, fontWeight = FontWeight.Bold, color = AccentRed)
                    )
                }
            }
        }
    }
}
