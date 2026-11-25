package com.drift.vehiclecare.data.model

import kotlinx.serialization.Serializable

@Serializable
enum class ReminderCategory {
    INSURANCE,
    PUC,
    SERVICING,
    CAR_WASH,
    TYRE_PRESSURE,
    FUEL,
    REPAIR,
    CUSTOM
}

@Serializable
data class Reminder(
    val id: String,
    val vehicleId: String,
    val title: String,
    val description: String = "",
    val dueDate: String,
    val dueTime: String? = null,
    val category: ReminderCategory,
    val isCompleted: Boolean = false,
    val googleCalendarEventId: String? = null
)

