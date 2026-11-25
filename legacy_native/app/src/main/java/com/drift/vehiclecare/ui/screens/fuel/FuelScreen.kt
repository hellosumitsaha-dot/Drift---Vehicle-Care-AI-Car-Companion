package com.drift.vehiclecare.ui.screens.fuel

import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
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
import androidx.compose.foundation.verticalScroll
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.text.KeyboardOptions
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Add
import androidx.compose.material.icons.filled.DeleteOutline
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.OutlinedTextFieldDefaults
import androidx.compose.material3.Surface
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
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.lifecycle.viewmodel.compose.viewModel
import com.drift.vehiclecare.R
import com.drift.vehiclecare.data.model.FuelRecord
import com.drift.vehiclecare.ui.components.DriftBottomNavBar
import com.drift.vehiclecare.ui.theme.BorderSubtle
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
import com.drift.vehiclecare.ui.theme.PoppinsHeading
import com.drift.vehiclecare.ui.theme.SubtitleGrey
import com.drift.vehiclecare.ui.theme.TextDark
import com.drift.vehiclecare.ui.theme.TextMuted
import com.drift.vehiclecare.ui.theme.TextPrimary
import com.drift.vehiclecare.ui.theme.TextSecondary
import com.drift.vehiclecare.ui.theme.TextWhite

@Composable
fun FuelScreen(
    modifier: Modifier = Modifier,
    viewModel: FuelViewModel = viewModel(),
    currentRoute: String = "fuel",
    onNavigateToRoute: (String) -> Unit = {}
) {
    val state by viewModel.uiState.collectAsState()

    when (val currentState = state) {
        is FuelUiState.Loading -> {
            Box(
                modifier = Modifier
                    .fillMaxSize()
                    .background(LowerContainerBg),
                contentAlignment = Alignment.Center
            ) {
                CircularProgressIndicator(color = PillBg)
            }
        }
        is FuelUiState.Error -> {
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
        is FuelUiState.Success -> {
            FuelContent(
                state = currentState,
                currentRoute = currentRoute,
                onNavigate = onNavigateToRoute,
                onAddClick = viewModel::openAddDialog,
                onDeleteClick = viewModel::deleteFuelRecord,
                modifier = modifier
            )

            if (currentState.showAddDialog) {
                AddFuelDialog(
                    onDismiss = viewModel::closeDialog,
                    onSave = viewModel::saveFuelRecord
                )
            }
        }
    }
}

@Composable
private fun FuelContent(
    state: FuelUiState.Success,
    currentRoute: String,
    onNavigate: (String) -> Unit,
    onAddClick: () -> Unit,
    onDeleteClick: (String) -> Unit,
    modifier: Modifier = Modifier
) {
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
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Column {
                        Text(
                            text = "Fuel & Efficiency",
                            fontSize = 22.sp,
                            fontFamily = PoppinsHeading,
                            fontWeight = FontWeight.Bold,
                            color = Color.White
                        )
                        Text(
                            text = "Average: ${state.averageMileageKmPerL} km/L • Total: ₹${state.totalSpent.toInt()}",
                            fontSize = 13.sp,
                            fontFamily = InterBody,
                            color = EmeraldPrimary
                        )
                    }

                    Box(
                        modifier = Modifier
                            .clip(CircleShape)
                            .background(EmeraldPrimary)
                            .clickable { onAddClick() }
                            .padding(horizontal = 14.dp, vertical = 8.dp),
                        contentAlignment = Alignment.Center
                    ) {
                        Row(verticalAlignment = Alignment.CenterVertically) {
                            Icon(
                                imageVector = Icons.Default.Add,
                                contentDescription = "Add Fill-up",
                                modifier = Modifier.size(16.dp),
                                tint = TextDark
                            )
                            Spacer(modifier = Modifier.width(4.dp))
                            Text(
                                text = "Refill",
                                fontSize = 12.sp,
                                fontWeight = FontWeight.Bold,
                                color = TextDark
                            )
                        }
                    }
                }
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
                    // Quick Stats Row
                    Row(
                        modifier = Modifier
                            .fillMaxWidth()
                            .padding(horizontal = 24.dp),
                        horizontalArrangement = Arrangement.spacedBy(10.dp)
                    ) {
                        FuelStatCard(
                            title = "Efficiency",
                            value = "${state.averageMileageKmPerL} km/L",
                            modifier = Modifier.weight(1f)
                        )
                        FuelStatCard(
                            title = "Total Litres",
                            value = "${state.totalLiters.toInt()} L",
                            modifier = Modifier.weight(1f)
                        )
                        FuelStatCard(
                            title = "Refills",
                            value = "${state.fuelLogs.size}",
                            modifier = Modifier.weight(1f)
                        )
                    }

                    Spacer(modifier = Modifier.height(18.dp))

                    Text(
                        text = "Refill History",
                        fontSize = 17.sp,
                        fontFamily = PoppinsHeading,
                        fontWeight = FontWeight.Bold,
                        color = Color.White,
                        modifier = Modifier.padding(horizontal = 24.dp)
                    )

                    Spacer(modifier = Modifier.height(12.dp))

                    // Fuel Logs
                    if (state.fuelLogs.isEmpty()) {
                        Box(
                            modifier = Modifier
                                .fillMaxWidth()
                                .weight(1f)
                                .padding(24.dp),
                            contentAlignment = Alignment.Center
                        ) {
                            Text(
                                text = "No fuel logs found.\nTap '+ Refill' to record a fill-up.",
                                color = TextSecondary,
                                fontSize = 13.sp,
                                fontFamily = InterBody
                            )
                        }
                    } else {
                        LazyColumn(
                            modifier = Modifier
                                .fillMaxWidth()
                                .weight(1f)
                                .padding(horizontal = 24.dp),
                            contentPadding = PaddingValues(bottom = 90.dp),
                            verticalArrangement = Arrangement.spacedBy(12.dp)
                        ) {
                            items(state.fuelLogs, key = { it.id }) { log ->
                                FuelRecordCard(
                                    record = log,
                                    onDelete = { onDeleteClick(log.id) }
                                )
                            }
                        }
                    }
                }
            }
        }
    }
}

@Composable
private fun FuelStatCard(
    title: String,
    value: String,
    modifier: Modifier = Modifier
) {
    Box(
        modifier = modifier
            .clip(RoundedCornerShape(14.dp))
            .background(DriftSurfaceCard)
            .border(1.dp, DriftSurfaceCardBorder, RoundedCornerShape(14.dp))
            .padding(12.dp)
    ) {
        Column {
            Text(text = title, fontSize = 10.sp, color = TextSecondary, fontFamily = InterBody)
            Spacer(modifier = Modifier.height(2.dp))
            Text(
                text = value,
                fontSize = 14.sp,
                fontWeight = FontWeight.Bold,
                color = if (title == "Efficiency") EmeraldPrimary else Color.White,
                fontFamily = PoppinsHeading
            )
        }
    }
}

@Composable
private fun FuelRecordCard(
    record: FuelRecord,
    onDelete: () -> Unit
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
                Text(
                    text = record.fuelStation,
                    fontSize = 15.sp,
                    fontFamily = PoppinsHeading,
                    fontWeight = FontWeight.Bold,
                    color = Color.White
                )

                Text(
                    text = "₹${record.amountPaid.toInt()}",
                    fontSize = 16.sp,
                    fontFamily = PoppinsHeading,
                    fontWeight = FontWeight.Bold,
                    color = EmeraldPrimary
                )
            }

            Spacer(modifier = Modifier.height(4.dp))

            Text(
                text = "${record.quantityLiters} Litres @ ₹${record.pricePerLiter}/L • ${record.fuelDate}",
                fontSize = 11.sp,
                fontFamily = InterBody,
                color = TextSecondary
            )

            Spacer(modifier = Modifier.height(4.dp))

            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically
            ) {
                Text(
                    text = "Odometer: ${record.odometerKm} km",
                    fontSize = 11.sp,
                    fontFamily = InterBody,
                    color = TextMuted
                )

                IconButton(onClick = onDelete, modifier = Modifier.size(24.dp)) {
                    Icon(
                        imageVector = Icons.Default.DeleteOutline,
                        contentDescription = "Delete",
                        tint = Color(0xFFEF4444),
                        modifier = Modifier.size(15.dp)
                    )
                }
            }

            if (record.notes.isNotBlank()) {
                Spacer(modifier = Modifier.height(4.dp))
                Text(
                    text = record.notes,
                    fontSize = 11.sp,
                    fontFamily = InterBody,
                    color = Color(0xFF34D37A)
                )
            }
        }
    }
}

@Composable
fun AddFuelDialog(
    onDismiss: () -> Unit,
    onSave: (date: String, litres: Double, amount: Double, odometer: Int, station: String, notes: String) -> Unit
) {
    var date by remember { mutableStateOf("") }
    var litres by remember { mutableStateOf("") }
    var amount by remember { mutableStateOf("") }
    var odometer by remember { mutableStateOf("") }
    var station by remember { mutableStateOf("") }
    var notes by remember { mutableStateOf("") }

    AlertDialog(
        onDismissRequest = onDismiss,
        title = {
            Text(
                text = "Record Fuel Refill",
                fontFamily = PoppinsHeading,
                fontWeight = FontWeight.Bold,
                color = Color.White
            )
        },
        containerColor = DriftSurfaceCard,
        text = {
            Column(
                modifier = Modifier
                    .fillMaxWidth()
                    .verticalScroll(rememberScrollState()),
                verticalArrangement = Arrangement.spacedBy(10.dp)
            ) {
                OutlinedTextField(
                    value = station,
                    onValueChange = { station = it },
                    label = { Text("Fuel Station / Brand", color = TextSecondary) },
                    colors = OutlinedTextFieldDefaults.colors(
                        focusedTextColor = Color.White,
                        unfocusedTextColor = Color.White,
                        focusedBorderColor = EmeraldPrimary,
                        unfocusedBorderColor = DriftSurfaceCardBorder,
                        focusedLabelColor = EmeraldPrimary,
                        unfocusedLabelColor = TextSecondary
                    ),
                    modifier = Modifier.fillMaxWidth()
                )

                Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    OutlinedTextField(
                        value = litres,
                        onValueChange = { litres = it },
                        label = { Text("Litres", color = TextSecondary) },
                        keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Decimal),
                        colors = OutlinedTextFieldDefaults.colors(
                            focusedTextColor = Color.White,
                            unfocusedTextColor = Color.White,
                            focusedBorderColor = EmeraldPrimary,
                            unfocusedBorderColor = DriftSurfaceCardBorder,
                            focusedLabelColor = EmeraldPrimary,
                            unfocusedLabelColor = TextSecondary
                        ),
                        modifier = Modifier.weight(1f)
                    )

                    OutlinedTextField(
                        value = amount,
                        onValueChange = { amount = it },
                        label = { Text("Total Paid (₹)", color = TextSecondary) },
                        keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number),
                        colors = OutlinedTextFieldDefaults.colors(
                            focusedTextColor = Color.White,
                            unfocusedTextColor = Color.White,
                            focusedBorderColor = EmeraldPrimary,
                            unfocusedBorderColor = DriftSurfaceCardBorder,
                            focusedLabelColor = EmeraldPrimary,
                            unfocusedLabelColor = TextSecondary
                        ),
                        modifier = Modifier.weight(1f)
                    )
                }

                Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    OutlinedTextField(
                        value = odometer,
                        onValueChange = { odometer = it },
                        label = { Text("Odometer (km)", color = TextSecondary) },
                        keyboardOptions = KeyboardOptions(keyboardType = KeyboardType.Number),
                        colors = OutlinedTextFieldDefaults.colors(
                            focusedTextColor = Color.White,
                            unfocusedTextColor = Color.White,
                            focusedBorderColor = EmeraldPrimary,
                            unfocusedBorderColor = DriftSurfaceCardBorder,
                            focusedLabelColor = EmeraldPrimary,
                            unfocusedLabelColor = TextSecondary
                        ),
                        modifier = Modifier.weight(1f)
                    )

                    OutlinedTextField(
                        value = date,
                        onValueChange = { date = it },
                        label = { Text("Date (YYYY-MM-DD)", color = TextSecondary) },
                        colors = OutlinedTextFieldDefaults.colors(
                            focusedTextColor = Color.White,
                            unfocusedTextColor = Color.White,
                            focusedBorderColor = EmeraldPrimary,
                            unfocusedBorderColor = DriftSurfaceCardBorder,
                            focusedLabelColor = EmeraldPrimary,
                            unfocusedLabelColor = TextSecondary
                        ),
                        modifier = Modifier.weight(1f)
                    )
                }

                OutlinedTextField(
                    value = notes,
                    onValueChange = { notes = it },
                    label = { Text("Notes (e.g. Tank-to-tank test)", color = TextSecondary) },
                    colors = OutlinedTextFieldDefaults.colors(
                        focusedTextColor = Color.White,
                        unfocusedTextColor = Color.White,
                        focusedBorderColor = EmeraldPrimary,
                        unfocusedBorderColor = DriftSurfaceCardBorder,
                        focusedLabelColor = EmeraldPrimary,
                        unfocusedLabelColor = TextSecondary
                    ),
                    modifier = Modifier.fillMaxWidth()
                )
            }
        },
        confirmButton = {
            Button(
                onClick = {
                    val l = litres.toDoubleOrNull() ?: 0.0
                    val a = amount.toDoubleOrNull() ?: 0.0
                    val o = odometer.toIntOrNull() ?: 0
                    if (l > 0 && a > 0) {
                        onSave(date, l, a, o, station, notes)
                    }
                },
                colors = ButtonDefaults.buttonColors(containerColor = EmeraldPrimary)
            ) {
                Text("Save Entry", color = LowerContainerBg, fontWeight = FontWeight.Bold)
            }
        },
        dismissButton = {
            TextButton(onClick = onDismiss) {
                Text("Cancel", color = TextSecondary)
            }
        }
    )
}
