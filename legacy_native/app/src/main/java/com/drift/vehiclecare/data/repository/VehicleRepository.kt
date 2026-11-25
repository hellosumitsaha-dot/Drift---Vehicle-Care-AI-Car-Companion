package com.drift.vehiclecare.data.repository

import com.drift.vehiclecare.data.model.FuelRecord
import com.drift.vehiclecare.data.model.Owner
import com.drift.vehiclecare.data.model.Reminder
import com.drift.vehiclecare.data.model.ServiceRecord
import com.drift.vehiclecare.data.model.Vehicle
import kotlinx.coroutines.flow.Flow

interface VehicleRepository {
    fun getPrimaryVehicle(): Flow<Vehicle?>
    fun getOwnerProfile(): Flow<Owner?>
    fun getActiveReminders(): Flow<List<Reminder>>
    fun getAllReminders(): Flow<List<Reminder>>
    fun getRecentServices(): Flow<List<ServiceRecord>>
    fun getFuelHistory(): Flow<List<FuelRecord>>
    
    suspend fun updateVehicle(vehicle: Vehicle)
    suspend fun updateOwner(owner: Owner)
    
    // Reminders CRUD
    suspend fun addReminder(reminder: Reminder)
    suspend fun updateReminder(reminder: Reminder)
    suspend fun deleteReminder(reminderId: String)
    suspend fun toggleReminderStatus(reminderId: String)
    
    // Service Records CRUD
    suspend fun addServiceRecord(service: ServiceRecord)
    suspend fun updateServiceRecord(service: ServiceRecord)
    suspend fun deleteServiceRecord(serviceId: String)
    
    // Fuel Tracking CRUD
    suspend fun addFuelRecord(fuelRecord: FuelRecord)
    suspend fun deleteFuelRecord(fuelRecordId: String)
}
