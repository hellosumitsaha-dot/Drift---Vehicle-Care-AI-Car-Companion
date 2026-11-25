package com.drift.vehiclecare.data.model

import kotlinx.serialization.Serializable

@Serializable
data class FuelRecord(
    val id: String,
    val vehicleId: String,
    val fuelDate: String,
    val quantityLiters: Double,
    val amountPaid: Double,
    val pricePerLiter: Double,
    val odometerKm: Int,
    val fuelStation: String,
    val notes: String = ""
)

