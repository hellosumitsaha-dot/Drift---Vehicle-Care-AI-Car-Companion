package com.drift.vehiclecare.ui.screens.home

import com.drift.vehiclecare.data.model.FuelRecord
import com.drift.vehiclecare.data.model.Owner
import com.drift.vehiclecare.data.model.Reminder
import com.drift.vehiclecare.data.model.ServiceRecord
import com.drift.vehiclecare.data.model.Vehicle

sealed interface HomeUiState {
    data object Loading : HomeUiState
    data class Success(
        val vehicle: Vehicle,
        val owner: Owner,
        val upcomingReminders: List<Reminder> = emptyList(),
        val latestService: ServiceRecord? = null,
        val latestFuel: FuelRecord? = null,
        val recentServices: List<ServiceRecord> = emptyList(),
        val recentFuel: List<FuelRecord> = emptyList(),
        val selectedTab: String = "home"
    ) : HomeUiState
    data class Error(val message: String) : HomeUiState
}
