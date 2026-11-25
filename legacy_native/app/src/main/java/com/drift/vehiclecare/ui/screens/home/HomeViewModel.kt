package com.drift.vehiclecare.ui.screens.home

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.drift.vehiclecare.data.model.FuelRecord
import com.drift.vehiclecare.data.model.Owner
import com.drift.vehiclecare.data.model.Reminder
import com.drift.vehiclecare.data.model.ServiceRecord
import com.drift.vehiclecare.data.model.Vehicle
import com.drift.vehiclecare.data.repository.MockVehicleRepository
import com.drift.vehiclecare.data.repository.VehicleRepository
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.combine
import kotlinx.coroutines.launch
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale
import java.util.UUID

class HomeViewModel(
    private val repository: VehicleRepository = MockVehicleRepository()
) : ViewModel() {

    private val _uiState = MutableStateFlow<HomeUiState>(HomeUiState.Loading)
    val uiState: StateFlow<HomeUiState> = _uiState.asStateFlow()

    private val _currentTab = MutableStateFlow("home")

    init {
        loadHomeData()
    }

    private fun loadHomeData() {
        viewModelScope.launch {
            combine(
                repository.getPrimaryVehicle(),
                repository.getOwnerProfile(),
                repository.getActiveReminders(),
                repository.getRecentServices(),
                repository.getFuelHistory(),
                _currentTab
            ) { args: Array<Any?> ->
                val vehicle = args[0] as? Vehicle
                val owner = args[1] as? Owner
                val reminders = (args[2] as? List<*>)?.filterIsInstance<Reminder>() ?: emptyList()
                val services = (args[3] as? List<*>)?.filterIsInstance<ServiceRecord>() ?: emptyList()
                val fuel = (args[4] as? List<*>)?.filterIsInstance<FuelRecord>() ?: emptyList()
                val tab = (args[5] as? String) ?: "home"

                if (vehicle != null && owner != null) {
                    HomeUiState.Success(
                        vehicle = vehicle,
                        owner = owner,
                        upcomingReminders = reminders,
                        latestService = services.firstOrNull(),
                        latestFuel = fuel.firstOrNull(),
                        recentServices = services,
                        recentFuel = fuel,
                        selectedTab = tab
                    )
                } else {
                    HomeUiState.Error("Vehicle or owner profile data not found.")
                }
            }.collect { state ->
                _uiState.value = state
            }
        }
    }

    fun selectTab(route: String) {
        _currentTab.value = route
    }

    fun updateOdometer(newKm: Int) {
        val currentVehicle = (_uiState.value as? HomeUiState.Success)?.vehicle ?: return
        viewModelScope.launch {
            repository.updateVehicle(
                currentVehicle.copy(
                    currentOdometerKm = newKm,
                    totalKmDriven = newKm
                )
            )
        }
    }

    fun quickLogFuel(litres: Double, cost: Double, station: String) {
        val currentVehicle = (_uiState.value as? HomeUiState.Success)?.vehicle ?: return
        viewModelScope.launch {
            val dateStr = SimpleDateFormat("dd MMM yyyy", Locale.getDefault()).format(Date())
            repository.addFuelRecord(
                FuelRecord(
                    id = "fuel_${UUID.randomUUID().toString().take(8)}",
                    vehicleId = currentVehicle.id,
                    fuelDate = dateStr,
                    odometerKm = currentVehicle.currentOdometerKm,
                    quantityLiters = litres,
                    pricePerLiter = if (litres > 0) cost / litres else 102.5,
                    amountPaid = cost,
                    fuelStation = station.ifBlank { "Fuel Station" }
                )
            )
        }
    }

    fun quickLogService(title: String, cost: Double, category: String) {
        val currentVehicle = (_uiState.value as? HomeUiState.Success)?.vehicle ?: return
        viewModelScope.launch {
            val dateStr = SimpleDateFormat("dd MMM yyyy", Locale.getDefault()).format(Date())
            repository.addServiceRecord(
                ServiceRecord(
                    id = "srv_${UUID.randomUUID().toString().take(8)}",
                    vehicleId = currentVehicle.id,
                    serviceDate = dateStr,
                    odometerKm = currentVehicle.currentOdometerKm,
                    serviceCategory = category.ifBlank { "Routine" },
                    title = title.ifBlank { "Vehicle Maintenance" },
                    costAmount = cost,
                    serviceCentreName = "Authorized Service Hub",
                    notes = "Logged via Quick Action"
                )
            )
        }
    }
}
