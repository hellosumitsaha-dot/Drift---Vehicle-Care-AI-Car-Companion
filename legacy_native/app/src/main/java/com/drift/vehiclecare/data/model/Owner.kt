package com.drift.vehiclecare.data.model

import kotlinx.serialization.Serializable

@Serializable
data class Owner(
    val id: String,
    val fullName: String,
    val email: String,
    val phoneNumber: String? = null,
    val avatarUrl: String? = null,
    val address: String? = null
)

