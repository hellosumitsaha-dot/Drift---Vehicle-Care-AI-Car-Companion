package com.drift.vehiclecare.ui.screens.services

import com.drift.vehiclecare.data.model.Reminder
import com.drift.vehiclecare.data.model.ServiceRecord
import com.drift.vehiclecare.data.model.Vehicle

sealed interface ServicesUiState {
    data object Loading : ServicesUiState
    data class Success(
        val services: List<ServiceRecord>,
        val vehicle: Vehicle? = null,
        val reminders: List<Reminder> = emptyList(),
        val selectedCategory: String = "All",
        val totalCost: Double = 0.0,
        val showAddEditDialog: Boolean = false,
        val editingService: ServiceRecord? = null,
        val showDiagnosticsDialog: Boolean = false
    ) : ServicesUiState
    data class Error(val message: String) : ServicesUiState
}
