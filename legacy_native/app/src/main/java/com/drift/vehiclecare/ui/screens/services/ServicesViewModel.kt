package com.drift.vehiclecare.ui.screens.services

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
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
import java.util.UUID

class ServicesViewModel(
    private val repository: VehicleRepository = MockVehicleRepository()
) : ViewModel() {

    private val _selectedCategory = MutableStateFlow("All")
    private val _showDialog = MutableStateFlow(false)
    private val _editingService = MutableStateFlow<ServiceRecord?>(null)
    private val _showDiagnosticsDialog = MutableStateFlow(false)

    private val _uiState = MutableStateFlow<ServicesUiState>(ServicesUiState.Loading)
    val uiState: StateFlow<ServicesUiState> = _uiState.asStateFlow()

    init {
        loadServices()
    }

    private fun loadServices() {
        viewModelScope.launch {
            combine(
                repository.getRecentServices(),
                repository.getPrimaryVehicle(),
                repository.getActiveReminders(),
                _selectedCategory,
                _showDialog,
                _editingService,
                _showDiagnosticsDialog
            ) { args: Array<Any?> ->
                val allServices = (args[0] as? List<*>)?.filterIsInstance<ServiceRecord>() ?: emptyList()
                val vehicle = args[1] as? Vehicle
                val reminders = (args[2] as? List<*>)?.filterIsInstance<Reminder>() ?: emptyList()
                val category = (args[3] as? String) ?: "All"
                val showDialog = (args[4] as? Boolean) ?: false
                val editingRecord = args[5] as? ServiceRecord
                val showDiag = (args[6] as? Boolean) ?: false

                val filtered = if (category == "All") {
                    allServices
                } else {
                    allServices.filter { it.serviceCategory.equals(category, ignoreCase = true) }
                }
                val total = allServices.sumOf { it.costAmount }

                ServicesUiState.Success(
                    services = filtered,
                    vehicle = vehicle,
                    reminders = reminders,
                    selectedCategory = category,
                    totalCost = total,
                    showAddEditDialog = showDialog,
                    editingService = editingRecord,
                    showDiagnosticsDialog = showDiag
                )
            }.collect { state ->
                _uiState.value = state
            }
        }
    }

    fun selectCategory(category: String) {
        _selectedCategory.value = category
    }

    fun openAddServiceDialog() {
        _editingService.value = null
        _showDialog.value = true
    }

    fun openEditServiceDialog(service: ServiceRecord) {
        _editingService.value = service
        _showDialog.value = true
    }

    fun closeDialog() {
        _showDialog.value = false
        _editingService.value = null
    }

    fun openDiagnosticsDialog() {
        _showDiagnosticsDialog.value = true
    }

    fun closeDiagnosticsDialog() {
        _showDiagnosticsDialog.value = false
    }

    fun updateDiagnostics(
        frontPsi: Int,
        rearPsi: Int,
        batteryPercent: Int,
        batteryVoltage: String,
        oilCondition: String,
        freeServices: Int
    ) {
        val current = (_uiState.value as? ServicesUiState.Success)?.vehicle ?: return
        viewModelScope.launch {
            repository.updateVehicle(
                current.copy(
                    tyrePressureFrontPsi = frontPsi,
                    tyrePressureRearPsi = rearPsi,
                    batteryHealthPercent = batteryPercent,
                    batteryVoltage = batteryVoltage,
                    oilCondition = oilCondition,
                    freeServicesRemaining = freeServices
                )
            )
            closeDiagnosticsDialog()
        }
    }

    fun saveService(
        title: String,
        category: String,
        date: String,
        odometer: Int,
        cost: Double,
        centre: String,
        notes: String
    ) {
        viewModelScope.launch {
            val current = _editingService.value
            val vehId = (_uiState.value as? ServicesUiState.Success)?.vehicle?.id ?: "veh_01"
            if (current != null) {
                repository.updateServiceRecord(
                    current.copy(
                        title = title,
                        serviceCategory = category,
                        serviceDate = date,
                        odometerKm = odometer,
                        costAmount = cost,
                        serviceCentreName = centre,
                        notes = notes
                    )
                )
            } else {
                repository.addServiceRecord(
                    ServiceRecord(
                        id = "srv_${UUID.randomUUID().toString().take(8)}",
                        vehicleId = vehId,
                        title = title,
                        serviceCategory = category,
                        serviceDate = date,
                        odometerKm = odometer,
                        costAmount = cost,
                        serviceCentreName = centre,
                        notes = notes,
                        isCompleted = true
                    )
                )
            }
            closeDialog()
        }
    }

    fun deleteService(serviceId: String) {
        viewModelScope.launch {
            repository.deleteServiceRecord(serviceId)
        }
    }
}
