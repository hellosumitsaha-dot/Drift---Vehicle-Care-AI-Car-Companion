package com.drift.vehiclecare.data.model

import kotlinx.serialization.Serializable

@Serializable
data class ServiceRecord(
    val id: String,
    val vehicleId: String,
    val title: String,
    val serviceCategory: String, // Scheduled, Oil Change, Repairs, Battery, Tyres, General
    val serviceDate: String,
    val odometerKm: Int,
    val costAmount: Double,
    val serviceCentreName: String,
    val notes: String = "",
    val isCompleted: Boolean = true
)

