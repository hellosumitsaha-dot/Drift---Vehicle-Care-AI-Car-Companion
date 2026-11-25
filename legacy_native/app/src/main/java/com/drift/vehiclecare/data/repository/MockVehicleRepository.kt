package com.drift.vehiclecare.data.repository

import android.content.Context
import com.drift.vehiclecare.data.model.FuelRecord
import com.drift.vehiclecare.data.model.Owner
import com.drift.vehiclecare.data.model.Reminder
import com.drift.vehiclecare.data.model.ReminderCategory
import com.drift.vehiclecare.data.model.ServiceRecord
import com.drift.vehiclecare.data.model.Vehicle
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.map
import kotlinx.serialization.Serializable
import kotlinx.serialization.encodeToString
import kotlinx.serialization.json.Json

@Serializable
data class UserDataBundle(
    val vehicle: Vehicle,
    val owner: Owner,
    val reminders: List<Reminder> = emptyList(),
    val services: List<ServiceRecord> = emptyList(),
    val fuel: List<FuelRecord> = emptyList()
)

class MockVehicleRepository : VehicleRepository {

    companion object {
        private val json = Json { ignoreUnknownKeys = true; prettyPrint = false; coerceInputValues = true }
        private var appContext: Context? = null
        private var currentUserId: String? = null

        val SignedOutVehicle = Vehicle(
            id = "guest_veh",
            userId = "guest",
            name = "Input Car Name",
            manufacturer = "Input Make",
            modelName = "Input Car Model",
            registrationNumber = "e.g. MH 01 AB 1234",
            manufacturingYear = 2024,
            description = "Sign in to add and manage your vehicle details.",
            imageUrl = null,
            currentOdometerKm = 0,
            fuelType = "Petrol / Diesel / EV",
            transmission = "Automatic / Manual",
            engineCapacity = "e.g. 2,000 cc",
            horsepower = "e.g. 150 HP",
            features = emptyList(),
            insurancePolicyNumber = "Input Policy No.",
            insuranceExpiryDate = "YYYY-MM-DD",
            pucNumber = "Input PUC No.",
            pucExpiryDate = "YYYY-MM-DD",
            purchaseDate = "YYYY-MM-DD",
            rcNumber = "Input RC No.",
            drivingLicenceNumber = "Input DL No.",
            drivingLicenceExpiryDate = "YYYY-MM-DD",
            warrantyExpiryDate = "YYYY-MM-DD",
            fastagId = "Input FASTag ID",
            fastagBalance = 0.0,
            documentRenewalAlertsEnabled = true,
            oilCondition = "Good",
            oilChangeDueKm = 0,
            lastOilChangeDate = "Not recorded",
            tyrePressureFrontPsi = 32,
            tyrePressureRearPsi = 35,
            lastTyreRotationDate = "Not recorded",
            tyreRotationDueKm = 0,
            lastCarWashDate = "Not recorded",
            batteryHealthPercent = 100,
            batteryVoltage = "12.6 V",
            freeServicesRemaining = 0,
            dailyAverageKm = 0,
            totalKmDriven = 0
        )

        val SignedOutOwner = Owner(
            id = "guest",
            fullName = "Input Owner Name",
            email = "Sign in to add email",
            phoneNumber = "Input mobile number",
            avatarUrl = null,
            address = "Input city / address"
        )

        val DefaultVehicle = Vehicle(
            id = "veh_01",
            userId = "victor_01",
            name = "BMW M340i xDrive",
            manufacturer = "BMW",
            modelName = "M340i",
            registrationNumber = "MH 02 FB 8820",
            manufacturingYear = 2023,
            description = "3.0L Inline-6 TwinPower Turbo • Dravit Grey Metallic",
            imageUrl = null,
            currentOdometerKm = 42850,
            fuelType = "Petrol (XP95)",
            transmission = "8-Speed Steptronic",
            engineCapacity = "2,998 cc",
            horsepower = "382 HP",
            features = listOf("xDrive AWD", "M Sport Brakes", "Adaptive M Suspension", "Harman Kardon Audio"),
            insurancePolicyNumber = "BA-99214-2024",
            insuranceExpiryDate = "2026-08-14",
            pucNumber = "PUC-MH02-88321",
            pucExpiryDate = "2026-12-12",
            purchaseDate = "2023-04-15",
            rcNumber = "RC-MH02-2023-9912",
            drivingLicenceNumber = "DL-042011002345",
            drivingLicenceExpiryDate = "2030-10-18",
            warrantyExpiryDate = "2026-09-15",
            fastagId = "NETC-88219401",
            fastagBalance = 1450.0,
            documentRenewalAlertsEnabled = true,
            oilCondition = "Good (Optimal)",
            oilChangeDueKm = 50000,
            lastOilChangeDate = "18 Jan 2026",
            tyrePressureFrontPsi = 32,
            tyrePressureRearPsi = 35,
            lastTyreRotationDate = "10 Dec 2025",
            tyreRotationDueKm = 45000,
            lastCarWashDate = "19 Jan 2026",
            batteryHealthPercent = 98,
            batteryVoltage = "12.6 V",
            freeServicesRemaining = 2,
            dailyAverageKm = 32,
            totalKmDriven = 42850
        )

        val DefaultOwner = Owner(
            id = "victor_01",
            fullName = "Victor Vance",
            email = "victor.vance@driftcare.app",
            phoneNumber = "+91 98201 23456",
            avatarUrl = null,
            address = "12, Palm Groove, Bandra West, Mumbai"
        )

        val DefaultServices = listOf(
            ServiceRecord(
                id = "srv_01",
                vehicleId = "veh_01",
                serviceDate = "18 Jan 2026",
                odometerKm = 38000,
                serviceCategory = "Routine",
                title = "Full Synthetic Oil & Filter Replacement",
                costAmount = 4200.0,
                serviceCentreName = "Infinity BMW Service Hub",
                notes = "Castrol Edge 0W-30 Titanium FST + OEM Oil Filter. Multi-point diagnostics cleared."
            ),
            ServiceRecord(
                id = "srv_02",
                vehicleId = "veh_01",
                serviceDate = "10 Dec 2025",
                odometerKm = 35000,
                serviceCategory = "Tyres",
                title = "Tyre Rotation & Dynamic Wheel Balancing",
                costAmount = 1500.0,
                serviceCentreName = "Bridgestone Tyre Point",
                notes = "Rotated front to rear cross pattern. Nitrogen filled to 32 F / 35 R PSI."
            ),
            ServiceRecord(
                id = "srv_03",
                vehicleId = "veh_01",
                serviceDate = "22 Oct 2025",
                odometerKm = 30000,
                serviceCategory = "Brakes",
                title = "Front Brake Pads & Brake Fluid Flush",
                costAmount = 18500.0,
                serviceCentreName = "Infinity BMW Service Hub",
                notes = "Installed Brembo OEM spec performance pads. DOT 4 LV fluid bleed."
            ),
            ServiceRecord(
                id = "srv_04",
                vehicleId = "veh_01",
                serviceDate = "05 Sep 2025",
                odometerKm = 27500,
                serviceCategory = "Wash",
                title = "Gtechniq Ceramic Paint Seal & Interior Detail",
                costAmount = 4250.0,
                serviceCentreName = "Gtechniq Studio Car Spa",
                notes = "Deep interior steam wash + Gtechniq hydrophobic windshield coating."
            )
        )

        val DefaultReminders = listOf(
            Reminder(
                id = "rem_01",
                vehicleId = "veh_01",
                title = "Engine Oil & Major Inspection",
                dueDate = "2026-07-25",
                category = ReminderCategory.SERVICING,
                isCompleted = false,
                description = "Scheduled 50,000 km annual service"
            ),
            Reminder(
                id = "rem_02",
                vehicleId = "veh_01",
                title = "PUC Certificate Renewal",
                dueDate = "2026-12-12",
                category = ReminderCategory.PUC,
                isCompleted = false,
                description = "PUC valid till Dec 2026"
            ),
            Reminder(
                id = "rem_03",
                vehicleId = "veh_01",
                title = "Comprehensive Car Insurance",
                dueDate = "2026-08-14",
                category = ReminderCategory.INSURANCE,
                isCompleted = false,
                description = "Bajaj Allianz DriveSmart Policy"
            )
        )

        val DefaultFuel = listOf(
            FuelRecord(
                id = "fuel_01",
                vehicleId = "veh_01",
                fuelDate = "14 Jan 2026",
                odometerKm = 42800,
                quantityLiters = 45.0,
                pricePerLiter = 102.5,
                amountPaid = 4612.5,
                fuelStation = "IndianOil XP95 Bandra",
                notes = "Full tank refill"
            ),
            FuelRecord(
                id = "fuel_02",
                vehicleId = "veh_01",
                fuelDate = "02 Jan 2026",
                odometerKm = 42150,
                quantityLiters = 48.2,
                pricePerLiter = 102.5,
                amountPaid = 4940.5,
                fuelStation = "Shell V-Power Khar",
                notes = "Highway trip top up"
            )
        )

        private val primaryVehicleFlow = MutableStateFlow<Vehicle?>(DefaultVehicle)
        private val ownerFlow = MutableStateFlow<Owner?>(DefaultOwner)
        private val remindersFlow = MutableStateFlow<List<Reminder>>(DefaultReminders)
        private val servicesFlow = MutableStateFlow<List<ServiceRecord>>(DefaultServices)
        private val fuelFlow = MutableStateFlow<List<FuelRecord>>(DefaultFuel)

        fun setSignedOutState(context: Context? = null) {
            if (context != null) appContext = context.applicationContext
            currentUserId = null
            primaryVehicleFlow.value = SignedOutVehicle
            ownerFlow.value = SignedOutOwner
            remindersFlow.value = emptyList()
            servicesFlow.value = emptyList()
            fuelFlow.value = emptyList()
        }

        fun loadUserData(context: Context, userId: String, email: String, displayName: String) {
            appContext = context.applicationContext
            currentUserId = userId
            val prefs = context.getSharedPreferences("drift_user_data", Context.MODE_PRIVATE)
            val savedJson = prefs.getString("data_$userId", null)

            if (!savedJson.isNullOrBlank()) {
                try {
                    val bundle = json.decodeFromString<UserDataBundle>(savedJson)
                    primaryVehicleFlow.value = bundle.vehicle
                    ownerFlow.value = bundle.owner.copy(
                        fullName = if (bundle.owner.fullName.isNotBlank() && bundle.owner.fullName != "Input Owner Name") bundle.owner.fullName else displayName,
                        email = if (bundle.owner.email.isNotBlank() && bundle.owner.email != "Sign in to add email") bundle.owner.email else email
                    )
                    remindersFlow.value = bundle.reminders
                    servicesFlow.value = bundle.services
                    fuelFlow.value = bundle.fuel
                    return
                } catch (e: Exception) {
                    e.printStackTrace()
                }
            }

            // New user: Start from scratch with placeholder fields!
            val newOwner = Owner(
                id = userId,
                fullName = displayName.ifBlank { "Input Owner Name" },
                email = email.ifBlank { "Sign in to add email" },
                phoneNumber = null,
                avatarUrl = null,
                address = null
            )
            val newVehicle = Vehicle(
                id = "veh_$userId",
                userId = userId,
                name = "Input Car Name",
                manufacturer = "Input Make",
                modelName = "Input Car Model",
                registrationNumber = "e.g. MH 01 AB 1234",
                manufacturingYear = 2024,
                description = "Tap edit to customize your vehicle details",
                imageUrl = null,
                currentOdometerKm = 0,
                fuelType = "Petrol / Diesel / EV",
                transmission = "Automatic / Manual",
                engineCapacity = "e.g. 2,000 cc",
                horsepower = "e.g. 150 HP",
                features = emptyList(),
                insurancePolicyNumber = "Input Policy No.",
                insuranceExpiryDate = "",
                pucNumber = "Input PUC No.",
                pucExpiryDate = "",
                purchaseDate = "",
                rcNumber = "Input RC No.",
                drivingLicenceNumber = "Input DL No.",
                drivingLicenceExpiryDate = "",
                warrantyExpiryDate = "",
                fastagId = "Input FASTag ID",
                fastagBalance = 0.0,
                documentRenewalAlertsEnabled = true,
                oilCondition = "Good",
                oilChangeDueKm = 0,
                lastOilChangeDate = "Not recorded",
                tyrePressureFrontPsi = 32,
                tyrePressureRearPsi = 35,
                lastTyreRotationDate = "Not recorded",
                tyreRotationDueKm = 0,
                lastCarWashDate = "Not recorded",
                batteryHealthPercent = 100,
                batteryVoltage = "12.6 V",
                freeServicesRemaining = 0,
                dailyAverageKm = 0,
                totalKmDriven = 0
            )

            primaryVehicleFlow.value = newVehicle
            ownerFlow.value = newOwner
            remindersFlow.value = emptyList()
            servicesFlow.value = emptyList()
            fuelFlow.value = emptyList()

            persistCurrentUserData()
        }

        fun persistCurrentUserData() {
            val uid = currentUserId ?: return
            val ctx = appContext ?: return
            val vehicle = primaryVehicleFlow.value ?: return
            val owner = ownerFlow.value ?: return
            try {
                val bundle = UserDataBundle(
                    vehicle = vehicle,
                    owner = owner,
                    reminders = remindersFlow.value,
                    services = servicesFlow.value,
                    fuel = fuelFlow.value
                )
                val jsonString = json.encodeToString(bundle)
                ctx.getSharedPreferences("drift_user_data", Context.MODE_PRIVATE)
                    .edit()
                    .putString("data_$uid", jsonString)
                    .apply()
            } catch (e: Exception) {
                e.printStackTrace()
            }
        }
    }

    override fun getPrimaryVehicle(): Flow<Vehicle?> = primaryVehicleFlow.asStateFlow()

    override fun getOwnerProfile(): Flow<Owner?> = ownerFlow.asStateFlow()

    override fun getActiveReminders(): Flow<List<Reminder>> =
        remindersFlow.map { list -> list.filter { !it.isCompleted } }

    override fun getAllReminders(): Flow<List<Reminder>> = remindersFlow.asStateFlow()

    override fun getRecentServices(): Flow<List<ServiceRecord>> = servicesFlow.asStateFlow()

    override fun getFuelHistory(): Flow<List<FuelRecord>> = fuelFlow.asStateFlow()

    override suspend fun updateVehicle(vehicle: Vehicle) {
        primaryVehicleFlow.value = vehicle
        persistCurrentUserData()
    }

    override suspend fun updateOwner(owner: Owner) {
        ownerFlow.value = owner
        persistCurrentUserData()
    }

    // Reminders CRUD
    override suspend fun addReminder(reminder: Reminder) {
        remindersFlow.value = listOf(reminder) + remindersFlow.value
        persistCurrentUserData()
    }

    override suspend fun updateReminder(reminder: Reminder) {
        remindersFlow.value = remindersFlow.value.map {
            if (it.id == reminder.id) reminder else it
        }
        persistCurrentUserData()
    }

    override suspend fun deleteReminder(reminderId: String) {
        remindersFlow.value = remindersFlow.value.filter { it.id != reminderId }
        persistCurrentUserData()
    }

    override suspend fun toggleReminderStatus(reminderId: String) {
        remindersFlow.value = remindersFlow.value.map {
            if (it.id == reminderId) it.copy(isCompleted = !it.isCompleted) else it
        }
        persistCurrentUserData()
    }

    // Service Records CRUD
    override suspend fun addServiceRecord(service: ServiceRecord) {
        servicesFlow.value = listOf(service) + servicesFlow.value
        persistCurrentUserData()
    }

    override suspend fun updateServiceRecord(service: ServiceRecord) {
        servicesFlow.value = servicesFlow.value.map {
            if (it.id == service.id) service else it
        }
        persistCurrentUserData()
    }

    override suspend fun deleteServiceRecord(serviceId: String) {
        servicesFlow.value = servicesFlow.value.filter { it.id != serviceId }
        persistCurrentUserData()
    }

    // Fuel Records CRUD
    override suspend fun addFuelRecord(fuelRecord: FuelRecord) {
        fuelFlow.value = listOf(fuelRecord) + fuelFlow.value
        persistCurrentUserData()
    }

    override suspend fun deleteFuelRecord(fuelRecordId: String) {
        fuelFlow.value = fuelFlow.value.filter { it.id != fuelRecordId }
        persistCurrentUserData()
    }
}
