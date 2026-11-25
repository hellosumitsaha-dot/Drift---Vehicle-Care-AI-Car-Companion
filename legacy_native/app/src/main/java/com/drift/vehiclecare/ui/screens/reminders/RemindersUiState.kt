package com.drift.vehiclecare.ui.screens.reminders

import com.drift.vehiclecare.data.model.Reminder

sealed interface RemindersUiState {
    data object Loading : RemindersUiState
    data class Success(
        val reminders: List<Reminder>,
        val activeCount: Int = 0,
        val completedCount: Int = 0,
        val selectedFilter: String = "All",
        val showAddEditDialog: Boolean = false,
        val editingReminder: Reminder? = null
    ) : RemindersUiState
    data class Error(val message: String) : RemindersUiState
}

