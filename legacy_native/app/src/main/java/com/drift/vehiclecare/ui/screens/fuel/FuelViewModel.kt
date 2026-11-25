package com.drift.vehiclecare.ui.screens.fuel

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.drift.vehiclecare.data.model.FuelRecord
import com.drift.vehiclecare.data.repository.MockVehicleRepository
import com.drift.vehiclecare.data.repository.VehicleRepository
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.combine
import kotlinx.coroutines.launch
import java.util.UUID

class FuelViewModel(
    private val repository: VehicleRepository = MockVehicleRepository()
) : ViewModel() {

    private val _showDialog = MutableStateFlow(false)
    private val _uiState = MutableStateFlow<FuelUiState>(FuelUiState.Loading)
    val uiState: StateFlow<FuelUiState> = _uiState.asStateFlow()

    init {
        loadFuelRecords()
    }

    private fun loadFuelRecords() {
        viewModelScope.launch {
            combine(
                repository.getFuelHistory(),
                _showDialog
            ) { logs, showDialog ->
                val totalSpent = logs.sumOf { it.amountPaid }
                val totalLiters = logs.sumOf { it.quantityLiters }

                // Calculate realistic mileage from consecutive fill-ups
                var avgKmPerL = 11.8
                if (logs.size >= 2) {
                    val deltaKm = (logs.first().odometerKm - logs.last().odometerKm).coerceAtLeast(0)
                    val litersConsumed = logs.dropLast(1).sumOf { it.quantityLiters }
                    if (litersConsumed > 0) {
                        avgKmPerL = String.format("%.1f", deltaKm / litersConsumed).toDoubleOrNull() ?: 11.8
                    }
                }

                FuelUiState.Success(
                    fuelLogs = logs,
                    totalSpent = totalSpent,
                    totalLiters = totalLiters,
                    averageMileageKmPerL = avgKmPerL,
                    showAddDialog = showDialog
                )
            }.collect { state ->
                _uiState.value = state
            }
        }
    }

    fun openAddDialog() {
        _showDialog.value = true
    }

    fun closeDialog() {
        _showDialog.value = false
    }

    fun saveFuelRecord(
        date: String,
        litres: Double,
        amount: Double,
        odometer: Int,
        station: String,
        notes: String
    ) {
        viewModelScope.launch {
            val pricePerL = if (litres > 0) amount / litres else 111.0
            val record = FuelRecord(
                id = UUID.randomUUID().toString(),
                vehicleId = "veh_001",
                fuelDate = date,
                quantityLiters = litres,
                amountPaid = amount,
                pricePerLiter = String.format("%.2f", pricePerL).toDoubleOrNull() ?: 111.0,
                odometerKm = odometer,
                fuelStation = station,
                notes = notes
            )
            repository.addFuelRecord(record)
            closeDialog()
        }
    }

    fun deleteFuelRecord(id: String) {
        viewModelScope.launch {
            repository.deleteFuelRecord(id)
        }
    }
}

