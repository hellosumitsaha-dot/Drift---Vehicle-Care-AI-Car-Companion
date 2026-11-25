package com.drift.vehiclecare.ui.screens.fuel

import com.drift.vehiclecare.data.model.FuelRecord

sealed interface FuelUiState {
    data object Loading : FuelUiState
    data class Success(
        val fuelLogs: List<FuelRecord>,
        val totalSpent: Double = 0.0,
        val totalLiters: Double = 0.0,
        val averageMileageKmPerL: Double = 11.8,
        val showAddDialog: Boolean = false
    ) : FuelUiState
    data class Error(val message: String) : FuelUiState
}

