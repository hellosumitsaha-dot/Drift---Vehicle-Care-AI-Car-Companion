package com.drift.vehiclecare.ui.screens.profile

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.drift.vehiclecare.data.model.Owner
import com.drift.vehiclecare.data.model.Vehicle
import com.drift.vehiclecare.data.repository.MockVehicleRepository
import com.drift.vehiclecare.data.repository.VehicleRepository
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.combine
import kotlinx.coroutines.launch

class ProfileViewModel(
    private val repository: VehicleRepository = MockVehicleRepository()
) : ViewModel() {

    private val _selectedSection = MutableStateFlow("Overview")
    private val _showEditOwnerDialog = MutableStateFlow(false)
    private val _showEditVehicleDialog = MutableStateFlow(false)
    private val _showEditDocsDialog = MutableStateFlow(false)

    private val _uiState = MutableStateFlow<ProfileUiState>(ProfileUiState.Loading)
    val uiState: StateFlow<ProfileUiState> = _uiState.asStateFlow()

    init {
        loadProfile()
    }

    private fun loadProfile() {
        viewModelScope.launch {
            combine(
                repository.getOwnerProfile(),
                repository.getPrimaryVehicle(),
                _selectedSection,
                _showEditOwnerDialog,
                _showEditVehicleDialog,
                _showEditDocsDialog
            ) { args: Array<Any?> ->
                val owner = args[0] as? Owner
                val vehicle = args[1] as? Vehicle
                val section = (args[2] as? String) ?: "Overview"
                val showOwner = (args[3] as? Boolean) ?: false
                val showVehicle = (args[4] as? Boolean) ?: false
                val showDocs = (args[5] as? Boolean) ?: false

                if (owner != null && vehicle != null) {
                    ProfileUiState.Success(
                        owner = owner,
                        vehicle = vehicle,
                        selectedSection = section,
                        showEditOwnerDialog = showOwner,
                        showEditVehicleDialog = showVehicle,
                        showEditDocsDialog = showDocs
                    )
                } else {
                    ProfileUiState.Error("Profile or vehicle data unavailable")
                }
            }.collect { state ->
                _uiState.value = state
            }
        }
    }

    fun selectSection(section: String) {
        _selectedSection.value = section
    }

    // Owner Dialog
    fun openEditOwnerDialog() {
        _showEditOwnerDialog.value = true
    }

    fun closeEditOwnerDialog() {
        _showEditOwnerDialog.value = false
    }

    fun saveOwner(fullName: String, email: String, phone: String, address: String) {
        val current = (_uiState.value as? ProfileUiState.Success)?.owner ?: return
        viewModelScope.launch {
            repository.updateOwner(
                current.copy(
                    fullName = fullName,
                    email = email,
                    phoneNumber = phone,
                    address = address
                )
            )
            closeEditOwnerDialog()
        }
    }

    // Vehicle Dialog
    fun openEditVehicleDialog() {
        _showEditVehicleDialog.value = true
    }

    fun closeEditVehicleDialog() {
        _showEditVehicleDialog.value = false
    }

    fun saveVehicle(
        name: String,
        manufacturer: String,
        modelName: String,
        regNumber: String,
        year: Int,
        odometer: Int,
        dailyAvgKm: Int,
        fuelType: String,
        transmission: String
    ) {
        val current = (_uiState.value as? ProfileUiState.Success)?.vehicle ?: return
        viewModelScope.launch {
            repository.updateVehicle(
                current.copy(
                    name = name,
                    manufacturer = manufacturer,
                    modelName = modelName,
                    registrationNumber = regNumber,
                    manufacturingYear = year,
                    currentOdometerKm = odometer,
                    totalKmDriven = odometer,
                    dailyAverageKm = dailyAvgKm,
                    fuelType = fuelType,
                    transmission = transmission
                )
            )
            closeEditVehicleDialog()
        }
    }

    // Documents Dialog
    fun openEditDocsDialog() {
        _showEditDocsDialog.value = true
    }

    fun closeEditDocsDialog() {
        _showEditDocsDialog.value = false
    }

    fun saveDocuments(
        insurancePolicy: String,
        insuranceExpiry: String,
        pucNumber: String,
        pucExpiry: String,
        rcNumber: String,
        dlNumber: String,
        dlExpiry: String,
        warrantyExpiry: String,
        fastagId: String,
        fastagBalance: Double
    ) {
        val current = (_uiState.value as? ProfileUiState.Success)?.vehicle ?: return
        viewModelScope.launch {
            repository.updateVehicle(
                current.copy(
                    insurancePolicyNumber = insurancePolicy,
                    insuranceExpiryDate = insuranceExpiry,
                    pucNumber = pucNumber,
                    pucExpiryDate = pucExpiry,
                    rcNumber = rcNumber,
                    drivingLicenceNumber = dlNumber,
                    drivingLicenceExpiryDate = dlExpiry,
                    warrantyExpiryDate = warrantyExpiry,
                    fastagId = fastagId,
                    fastagBalance = fastagBalance
                )
            )
            closeEditDocsDialog()
        }
    }

    fun toggleRenewalNotifications(enabled: Boolean) {
        val current = (_uiState.value as? ProfileUiState.Success)?.vehicle ?: return
        viewModelScope.launch {
            repository.updateVehicle(
                current.copy(documentRenewalAlertsEnabled = enabled)
            )
        }
    }
}
