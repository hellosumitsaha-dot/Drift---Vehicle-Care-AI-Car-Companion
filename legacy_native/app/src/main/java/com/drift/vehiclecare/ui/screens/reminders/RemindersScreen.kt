package com.drift.vehiclecare.ui.screens.reminders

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
import androidx.compose.foundation.verticalScroll
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Add
import androidx.compose.material.icons.filled.Check
import androidx.compose.material.icons.filled.DeleteOutline
import androidx.compose.material.icons.filled.Edit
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
import androidx.compose.ui.text.style.TextDecoration
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.lifecycle.viewmodel.compose.viewModel
import com.drift.vehiclecare.R
import com.drift.vehiclecare.data.model.Reminder
import com.drift.vehiclecare.data.model.ReminderCategory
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
import com.drift.vehiclecare.ui.theme.PillText
import com.drift.vehiclecare.ui.theme.PoppinsHeading
import com.drift.vehiclecare.ui.theme.SubtitleGrey
import com.drift.vehiclecare.ui.theme.TextDark
import com.drift.vehiclecare.ui.theme.TextMuted
import com.drift.vehiclecare.ui.theme.TextPrimary
import com.drift.vehiclecare.ui.theme.TextSecondary
import com.drift.vehiclecare.ui.theme.TextWhite

@Composable
fun RemindersScreen(
    modifier: Modifier = Modifier,
    viewModel: RemindersViewModel = viewModel(),
    currentRoute: String = "reminders",
    onNavigateToRoute: (String) -> Unit = {}
) {
    val state by viewModel.uiState.collectAsState()

    when (val currentState = state) {
        is RemindersUiState.Loading -> {
            Box(
                modifier = Modifier
                    .fillMaxSize()
                    .background(LowerContainerBg),
                contentAlignment = Alignment.Center
            ) {
                CircularProgressIndicator(color = PillBg)
            }
        }
        is RemindersUiState.Error -> {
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
        is RemindersUiState.Success -> {
            RemindersContent(
                state = currentState,
                currentRoute = currentRoute,
                onNavigate = onNavigateToRoute,
                onFilterSelect = viewModel::selectFilter,
                onToggleComplete = viewModel::toggleComplete,
                onAddClick = viewModel::openAddReminderDialog,
                onEditClick = viewModel::openEditReminderDialog,
                onDeleteClick = viewModel::deleteReminder,
                modifier = modifier
            )

            if (currentState.showAddEditDialog) {
                AddEditReminderDialog(
                    initial = currentState.editingReminder,
                    onDismiss = viewModel::closeDialog,
                    onSave = viewModel::saveReminder
                )
            }
        }
    }
}

@Composable
private fun RemindersContent(
    state: RemindersUiState.Success,
    currentRoute: String,
    onNavigate: (String) -> Unit,
    onFilterSelect: (String) -> Unit,
    onToggleComplete: (String) -> Unit,
    onAddClick: () -> Unit,
    onEditClick: (Reminder) -> Unit,
    onDeleteClick: (String) -> Unit,
    modifier: Modifier = Modifier
) {
    val filters = listOf("All", "Upcoming", "Completed", "Documents")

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

            // Top dark vignette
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

            // Header Content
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
                            text = "Vehicle Reminders",
                            fontSize = 22.sp,
                            fontFamily = PoppinsHeading,
                            fontWeight = FontWeight.Bold,
                            color = Color.White
                        )
                        Text(
                            text = "${state.activeCount} Active • ${state.completedCount} Completed",
                            fontSize = 13.sp,
                            fontFamily = InterBody,
                            color = EmeraldPrimary
                        )
                    }

                    // New Reminder Button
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
                                contentDescription = "Add Reminder",
                                modifier = Modifier.size(16.dp),
                                tint = TextDark
                            )
                            Spacer(modifier = Modifier.width(4.dp))
                            Text(
                                text = "New",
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
                    // Filter Pills Horizontal Row
                    Row(
                        modifier = Modifier
                            .fillMaxWidth()
                            .padding(horizontal = 24.dp)
                            .horizontalScroll(rememberScrollState()),
                        horizontalArrangement = Arrangement.spacedBy(8.dp)
                    ) {
                        filters.forEach { filter ->
                            val isSelected = state.selectedFilter == filter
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
                                    .clickable { onFilterSelect(filter) }
                                    .padding(horizontal = 14.dp),
                                contentAlignment = Alignment.Center
                            ) {
                                Text(
                                    text = filter,
                                    fontSize = 12.sp,
                                    fontFamily = InterBody,
                                    fontWeight = if (isSelected) FontWeight.Bold else FontWeight.Medium,
                                    color = if (isSelected) Color(0xFF2ECC71) else Color(0xFF94A39B)
                                )
                            }
                        }
                    }

                    Spacer(modifier = Modifier.height(18.dp))

                    // Reminders List
                    if (state.reminders.isEmpty()) {
                        Box(
                            modifier = Modifier
                                .fillMaxWidth()
                                .weight(1f)
                                .padding(24.dp),
                            contentAlignment = Alignment.Center
                        ) {
                            Text(
                                text = "No reminders in this category.\nTap '+ New' to schedule a reminder.",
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
                            items(state.reminders, key = { it.id }) { reminder ->
                                ReminderCard(
                                    reminder = reminder,
                                    onToggle = { onToggleComplete(reminder.id) },
                                    onEdit = { onEditClick(reminder) },
                                    onDelete = { onDeleteClick(reminder.id) }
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
private fun ReminderCard(
    reminder: Reminder,
    onToggle: () -> Unit,
    onEdit: () -> Unit,
    onDelete: () -> Unit
) {
    val isCompleted = reminder.isCompleted

    val (badgeBg, badgeBorder, badgeText) = when (reminder.category) {
        ReminderCategory.SERVICING, ReminderCategory.REPAIR -> Triple(Color(0xFF11261B), Color(0xFF1A432C), Color(0xFF2ECC71))
        ReminderCategory.PUC, ReminderCategory.INSURANCE -> Triple(Color(0xFF0E2230), Color(0xFF163850), Color(0xFF38BDF8))
        ReminderCategory.FUEL -> Triple(Color(0xFF2A1F0D), Color(0xFF4A3414), Color(0xFFF59E0B))
        ReminderCategory.CAR_WASH, ReminderCategory.TYRE_PRESSURE, ReminderCategory.CUSTOM -> Triple(Color(0xFF23142E), Color(0xFF3D2052), Color(0xFFA855F7))
    }

    Box(
        modifier = Modifier
            .fillMaxWidth()
            .clip(RoundedCornerShape(18.dp))
            .background(if (isCompleted) Color(0xFF0F1411) else DriftSurfaceCard)
            .border(
                1.dp,
                if (isCompleted) Color(0xFF19201C) else DriftSurfaceCardBorder,
                RoundedCornerShape(18.dp)
            )
            .padding(16.dp)
    ) {
        Row(
            modifier = Modifier.fillMaxWidth(),
            verticalAlignment = Alignment.Top
        ) {
            // Checkmark button
            Box(
                modifier = Modifier
                    .size(28.dp)
                    .clip(CircleShape)
                    .background(if (isCompleted) EmeraldPrimary else Color.Transparent)
                    .border(2.dp, EmeraldPrimary, CircleShape)
                    .clickable { onToggle() },
                contentAlignment = Alignment.Center
            ) {
                if (isCompleted) {
                    Icon(
                        imageVector = Icons.Default.Check,
                        contentDescription = "Completed",
                        modifier = Modifier.size(16.dp),
                        tint = LowerContainerBg
                    )
                }
            }

            Spacer(modifier = Modifier.width(14.dp))

            // Details Column
            Column(modifier = Modifier.weight(1f)) {
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    // Category Badge with automotive category colors from Color Inspo
                    Box(
                        modifier = Modifier
                            .clip(RoundedCornerShape(8.dp))
                            .background(badgeBg)
                            .border(1.dp, badgeBorder, RoundedCornerShape(8.dp))
                            .padding(horizontal = 8.dp, vertical = 2.dp)
                    ) {
                        Text(
                            text = reminder.category.name,
                            fontSize = 10.sp,
                            fontFamily = InterBody,
                            fontWeight = FontWeight.Bold,
                            color = badgeText
                        )
                    }

                    // Due Date
                    Text(
                        text = "${reminder.dueDate}${if (reminder.dueTime != null) " • ${reminder.dueTime}" else ""}",
                        fontSize = 11.sp,
                        fontFamily = InterBody,
                        color = if (isCompleted) TextMuted else EmeraldPrimary
                    )
                }

                Spacer(modifier = Modifier.height(6.dp))

                // Title
                Text(
                    text = reminder.title,
                    fontSize = 14.sp,
                    fontFamily = PoppinsHeading,
                    fontWeight = FontWeight.SemiBold,
                    color = if (isCompleted) TextMuted else TextWhite,
                    textDecoration = if (isCompleted) TextDecoration.LineThrough else TextDecoration.None
                )

                if (reminder.description.isNotBlank()) {
                    Spacer(modifier = Modifier.height(4.dp))
                    Text(
                        text = reminder.description,
                        fontSize = 11.sp,
                        fontFamily = InterBody,
                        color = TextSecondary,
                        lineHeight = 15.sp
                    )
                }

                Spacer(modifier = Modifier.height(6.dp))

                // Actions
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.End
                ) {
                    IconButton(onClick = onEdit, modifier = Modifier.size(26.dp)) {
                        Icon(
                            imageVector = Icons.Default.Edit,
                            contentDescription = "Edit",
                            tint = EmeraldPrimary,
                            modifier = Modifier.size(15.dp)
                        )
                    }
                    Spacer(modifier = Modifier.width(6.dp))
                    IconButton(onClick = onDelete, modifier = Modifier.size(26.dp)) {
                        Icon(
                            imageVector = Icons.Default.DeleteOutline,
                            contentDescription = "Delete",
                            tint = Color(0xFFEF4444),
                            modifier = Modifier.size(15.dp)
                        )
                    }
                }
            }
        }
    }
}

@Composable
fun AddEditReminderDialog(
    initial: Reminder?,
    onDismiss: () -> Unit,
    onSave: (title: String, description: String, date: String, time: String, category: ReminderCategory) -> Unit
) {
    var title by remember { mutableStateOf(initial?.title ?: "") }
    var description by remember { mutableStateOf(initial?.description ?: "") }
    var date by remember { mutableStateOf(initial?.dueDate ?: "") }
    var time by remember { mutableStateOf(initial?.dueTime ?: "") }
    var category by remember { mutableStateOf(initial?.category ?: ReminderCategory.CUSTOM) }

    AlertDialog(
        onDismissRequest = onDismiss,
        title = {
            Text(
                text = if (initial != null) "Edit Reminder" else "New Vehicle Reminder",
                fontFamily = PoppinsHeading,
                fontWeight = FontWeight.Bold,
                color = TextWhite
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
                    value = title,
                    onValueChange = { title = it },
                    label = { Text("Reminder Title", color = TextSecondary) },
                    colors = OutlinedTextFieldDefaults.colors(
                        focusedTextColor = TextWhite,
                        unfocusedTextColor = TextWhite,
                        focusedBorderColor = EmeraldPrimary,
                        unfocusedBorderColor = DriftSurfaceCardBorder,
                        focusedLabelColor = EmeraldPrimary,
                        unfocusedLabelColor = TextSecondary
                    ),
                    modifier = Modifier.fillMaxWidth()
                )

                OutlinedTextField(
                    value = description,
                    onValueChange = { description = it },
                    label = { Text("Description / Action details", color = TextSecondary) },
                    colors = OutlinedTextFieldDefaults.colors(
                        focusedTextColor = TextWhite,
                        unfocusedTextColor = TextWhite,
                        focusedBorderColor = EmeraldPrimary,
                        unfocusedBorderColor = DriftSurfaceCardBorder,
                        focusedLabelColor = EmeraldPrimary,
                        unfocusedLabelColor = TextSecondary
                    ),
                    modifier = Modifier.fillMaxWidth()
                )

                Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    OutlinedTextField(
                        value = date,
                        onValueChange = { date = it },
                        label = { Text("Date (YYYY-MM-DD)", color = TextSecondary) },
                        colors = OutlinedTextFieldDefaults.colors(
                            focusedTextColor = TextWhite,
                            unfocusedTextColor = TextWhite,
                            focusedBorderColor = EmeraldPrimary,
                            unfocusedBorderColor = DriftSurfaceCardBorder,
                            focusedLabelColor = EmeraldPrimary,
                            unfocusedLabelColor = TextSecondary
                        ),
                        modifier = Modifier.weight(1f)
                    )

                    OutlinedTextField(
                        value = time,
                        onValueChange = { time = it },
                        label = { Text("Time (e.g. 10:00 AM)", color = TextSecondary) },
                        colors = OutlinedTextFieldDefaults.colors(
                            focusedTextColor = TextWhite,
                            unfocusedTextColor = TextWhite,
                            focusedBorderColor = EmeraldPrimary,
                            unfocusedBorderColor = DriftSurfaceCardBorder,
                            focusedLabelColor = EmeraldPrimary,
                            unfocusedLabelColor = TextSecondary
                        ),
                        modifier = Modifier.weight(1f)
                    )
                }

                // Category Selection Pills
                Text("Category", fontSize = 12.sp, color = TextSecondary, fontWeight = FontWeight.SemiBold)
                Row(
                    modifier = Modifier
                        .fillMaxWidth()
                        .horizontalScroll(rememberScrollState()),
                    horizontalArrangement = Arrangement.spacedBy(6.dp)
                ) {
                    ReminderCategory.values().forEach { cat ->
                        val isCatSelected = category == cat
                        Box(
                            modifier = Modifier
                                .clip(RoundedCornerShape(12.dp))
                                .background(if (isCatSelected) Color(0xFF163323) else DriftSurfaceElevated)
                                .border(
                                    1.dp,
                                    if (isCatSelected) Color(0xFF224E33) else DriftSurfaceElevatedBorder,
                                    RoundedCornerShape(12.dp)
                                )
                                .clickable { category = cat }
                                .padding(horizontal = 10.dp, vertical = 6.dp)
                        ) {
                            Text(
                                text = cat.name,
                                fontSize = 10.sp,
                                fontWeight = FontWeight.Bold,
                                color = if (isCatSelected) Color(0xFF2ECC71) else TextSecondary
                            )
                        }
                    }
                }
            }
        },
        confirmButton = {
            Button(
                onClick = {
                    if (title.isNotBlank()) {
                        onSave(title, description, date, time, category)
                    }
                },
                colors = ButtonDefaults.buttonColors(containerColor = EmeraldPrimary)
            ) {
                Text("Save Reminder", color = LowerContainerBg, fontWeight = FontWeight.Bold)
            }
        },
        dismissButton = {
            TextButton(onClick = onDismiss) {
                Text("Cancel", color = TextSecondary)
            }
        }
    )
}
