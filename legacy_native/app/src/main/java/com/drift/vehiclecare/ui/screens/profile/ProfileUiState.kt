package com.drift.vehiclecare.ui.screens.profile

import com.drift.vehiclecare.data.model.Owner
import com.drift.vehiclecare.data.model.Vehicle

sealed interface ProfileUiState {
    data object Loading : ProfileUiState

    data class Success(
        val owner: Owner,
        val vehicle: Vehicle,
        val selectedSection: String = "Overview",
        val showEditOwnerDialog: Boolean = false,
        val showEditVehicleDialog: Boolean = false,
        val showEditDocsDialog: Boolean = false
    ) : ProfileUiState

    data class Error(val message: String) : ProfileUiState
}

