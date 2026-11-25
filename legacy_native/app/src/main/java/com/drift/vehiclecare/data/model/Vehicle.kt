package com.drift.vehiclecare.data.model

import kotlinx.serialization.Serializable

@Serializable
data class Vehicle(
    val id: String,
    val userId: String,
    val name: String,
    val manufacturer: String,
    val modelName: String,
    val registrationNumber: String,
    val manufacturingYear: Int,
    val description: String,
    val imageUrl: String? = null,
    val currentOdometerKm: Int,
    val fuelType: String,
    val transmission: String,
    val engineCapacity: String,
    val horsepower: String,
    val features: List<String> = emptyList(),
    val insurancePolicyNumber: String? = null,
    val insuranceExpiryDate: String? = null,
    val pucNumber: String? = null,
    val pucExpiryDate: String? = null,
    val purchaseDate: String? = null,
    // Pillar 02: Documents & Expiry Alerts
    val rcNumber: String? = null,
    val drivingLicenceNumber: String? = null,
    val drivingLicenceExpiryDate: String? = null,
    val warrantyExpiryDate: String? = null,
    val fastagId: String? = null,
    val fastagBalance: Double? = 1450.0,
    val documentRenewalAlertsEnabled: Boolean = true,
    // Pillar 01: Vehicle Care & Maintenance Diagnostics
    val oilCondition: String = "Good",
    val oilChangeDueKm: Int = 50000,
    val lastOilChangeDate: String? = "18 Jan 2026",
    val tyrePressureFrontPsi: Int = 32,
    val tyrePressureRearPsi: Int = 35,
    val lastTyreRotationDate: String? = "10 Dec 2025",
    val tyreRotationDueKm: Int = 45000,
    val lastCarWashDate: String? = "19 Jan 2026",
    val batteryHealthPercent: Int = 98,
    val batteryVoltage: String = "12.6 V",
    val freeServicesRemaining: Int = 2,
    // Pillar 03: Profile & Tracking
    val dailyAverageKm: Int = 32,
    val totalKmDriven: Int = 42850
)
