package com.drift.vehiclecare.ui.screens.map

data class NearbyPlace(
    val id: String,
    val name: String,
    val category: String, // Petrol Pump, Workshop, Tyre Shop, Car Wash, Battery
    val address: String,
    val distanceKm: Double,
    val rating: Double,
    val isOpenNow: Boolean,
    val phoneNumber: String = "+91 98200 12345"
)

sealed interface MapUiState {
    data object Loading : MapUiState
    data class Success(
        val places: List<NearbyPlace>,
        val selectedCategory: String = "All",
        val userLocationName: String = "Bandra West, Mumbai",
        val hasLocationPermission: Boolean = true
    ) : MapUiState
    data class Error(val message: String) : MapUiState
}

