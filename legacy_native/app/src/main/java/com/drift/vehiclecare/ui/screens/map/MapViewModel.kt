package com.drift.vehiclecare.ui.screens.map

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.launch

class MapViewModel : ViewModel() {

    private val allSamplePlaces = listOf(
        NearbyPlace(
            id = "p_1",
            name = "Shell V-Power & Fuel Station",
            category = "Petrol Pump",
            address = "Linking Road, Bandra West",
            distanceKm = 0.8,
            rating = 4.8,
            isOpenNow = true,
            phoneNumber = "+91 22 2640 1122"
        ),
        NearbyPlace(
            id = "p_2",
            name = "Porsche Authorised Service Centre",
            category = "Workshop",
            address = "Prabhadevi Industrial Estate",
            distanceKm = 4.2,
            rating = 4.9,
            isOpenNow = true,
            phoneNumber = "+91 22 6650 9911"
        ),
        NearbyPlace(
            id = "p_3",
            name = "Speedway 24/7 Puncture & Tyres",
            category = "Tyre Shop",
            address = "Near Turner Road Junction",
            distanceKm = 1.1,
            rating = 4.7,
            isOpenNow = true,
            phoneNumber = "+91 98211 44332"
        ),
        NearbyPlace(
            id = "p_4",
            name = "Gtechniq Studio Car Spa & Wash",
            category = "Car Wash",
            address = "SVT Road, Khar West",
            distanceKm = 2.4,
            rating = 4.8,
            isOpenNow = true,
            phoneNumber = "+91 98200 88776"
        ),
        NearbyPlace(
            id = "p_5",
            name = "Exide Care & Amaron Battery Hub",
            category = "Battery",
            address = "Hill Road, Bandra",
            distanceKm = 1.9,
            rating = 4.6,
            isOpenNow = true,
            phoneNumber = "+91 22 2642 9000"
        ),
        NearbyPlace(
            id = "p_6",
            name = "IndianOil XP95 Premium Fuel",
            category = "Petrol Pump",
            address = "S.V. Road, Santacruz West",
            distanceKm = 3.1,
            rating = 4.5,
            isOpenNow = true,
            phoneNumber = "+91 22 2618 3344"
        )
    )

    private val _selectedCategory = MutableStateFlow("All")
    private val _uiState = MutableStateFlow<MapUiState>(MapUiState.Loading)
    val uiState: StateFlow<MapUiState> = _uiState.asStateFlow()

    init {
        filterPlaces("All")
    }

    fun filterCategory(category: String) {
        _selectedCategory.value = category
        filterPlaces(category)
    }

    private fun filterPlaces(category: String) {
        val filtered = if (category == "All") {
            allSamplePlaces
        } else {
            allSamplePlaces.filter { it.category.equals(category, ignoreCase = true) }
        }
        _uiState.value = MapUiState.Success(
            places = filtered,
            selectedCategory = category,
            userLocationName = "Bandra West, Mumbai",
            hasLocationPermission = true
        )
    }
}

