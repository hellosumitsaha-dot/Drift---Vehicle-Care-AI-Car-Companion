package com.drift.vehiclecare.data.drive

import android.app.Activity
import android.content.Context
import android.content.Intent
import androidx.core.content.FileProvider
import com.drift.vehiclecare.data.model.FuelRecord
import com.drift.vehiclecare.data.model.Reminder
import com.drift.vehiclecare.data.model.ServiceRecord
import com.drift.vehiclecare.data.model.Vehicle
import org.json.JSONArray
import org.json.JSONObject
import java.io.File
import java.io.FileOutputStream
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

/**
 * Google Drive and Cloud Storage Backup Manager.
 *
 * Formats full vehicle care archive (vehicles, maintenance records, fuel logs, reminders)
 * and dispatches it directly into Google Drive via Android's Storage Access Framework / Drive integration.
 */
class GoogleDriveBackupManager(private val context: Context) {

    fun generateBackupJson(
        vehicle: Vehicle?,
        services: List<ServiceRecord>,
        reminders: List<Reminder>,
        fuelLogs: List<FuelRecord>
    ): String {
        val root = JSONObject()
        root.put("app", "Drift Vehicle Care")
        root.put("version", "1.0.0")
        root.put("exported_at", SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ssZ", Locale.getDefault()).format(Date()))

        // Vehicle metadata
        if (vehicle != null) {
            val vehicleObj = JSONObject().apply {
                put("id", vehicle.id)
                put("name", vehicle.name)
                put("manufacturer", vehicle.manufacturer)
                put("model_name", vehicle.modelName)
                put("registration_number", vehicle.registrationNumber)
                put("manufacturing_year", vehicle.manufacturingYear)
                put("current_odometer_km", vehicle.currentOdometerKm)
                put("fuel_type", vehicle.fuelType)
                put("transmission", vehicle.transmission)
                put("engine_capacity", vehicle.engineCapacity)
                put("horsepower", vehicle.horsepower)
                put("insurance_policy_number", vehicle.insurancePolicyNumber)
                put("insurance_expiry_date", vehicle.insuranceExpiryDate)
                put("puc_number", vehicle.pucNumber)
                put("puc_expiry_date", vehicle.pucExpiryDate)
                put("description", vehicle.description)
            }
            root.put("vehicle", vehicleObj)
        }

        // Services
        val servicesArray = JSONArray()
        services.forEach { s ->
            val obj = JSONObject().apply {
                put("id", s.id)
                put("title", s.title)
                put("service_category", s.serviceCategory)
                put("service_date", s.serviceDate)
                put("odometer_km", s.odometerKm)
                put("cost_amount", s.costAmount)
                put("service_centre_name", s.serviceCentreName)
                put("notes", s.notes)
                put("is_completed", s.isCompleted)
            }
            servicesArray.put(obj)
        }
        root.put("services", servicesArray)

        // Fuel Records
        val fuelArray = JSONArray()
        fuelLogs.forEach { f ->
            val obj = JSONObject().apply {
                put("id", f.id)
                put("fuel_date", f.fuelDate)
                put("quantity_liters", f.quantityLiters)
                put("amount_paid", f.amountPaid)
                put("price_per_liter", f.pricePerLiter)
                put("odometer_km", f.odometerKm)
                put("fuel_station", f.fuelStation)
                put("notes", f.notes)
            }
            fuelArray.put(obj)
        }
        root.put("fuel_records", fuelArray)

        // Reminders
        val remindersArray = JSONArray()
        reminders.forEach { r ->
            val obj = JSONObject().apply {
                put("id", r.id)
                put("title", r.title)
                put("description", r.description)
                put("due_date", r.dueDate)
                put("due_time", r.dueTime)
                put("category", r.category.name)
                put("is_completed", r.isCompleted)
            }
            remindersArray.put(obj)
        }
        root.put("reminders", remindersArray)

        return root.toString(2)
    }

    /**
     * Writes backup file to cache and dispatches to Google Drive via Android's native share / Drive save intent.
     */
    fun exportToGoogleDrive(
        activity: Activity,
        vehicle: Vehicle?,
        services: List<ServiceRecord>,
        reminders: List<Reminder>,
        fuelLogs: List<FuelRecord>
    ): Result<String> {
        return try {
            val dateStr = SimpleDateFormat("yyyyMMdd_HHmm", Locale.getDefault()).format(Date())
            val fileName = "drift_vehicle_backup_$dateStr.json"
            val file = File(activity.cacheDir, fileName)

            val jsonContent = generateBackupJson(vehicle, services, reminders, fuelLogs)
            FileOutputStream(file).use { out ->
                out.write(jsonContent.toByteArray(Charsets.UTF_8))
            }

            val uri = FileProvider.getUriForFile(
                activity,
                "${activity.packageName}.fileprovider",
                file
            )

            val sendIntent = Intent(Intent.ACTION_SEND).apply {
                type = "application/json"
                putExtra(Intent.EXTRA_STREAM, uri)
                putExtra(Intent.EXTRA_SUBJECT, "Drift Vehicle Care Cloud Backup ($dateStr)")
                putExtra(Intent.EXTRA_TEXT, "Drift vehicle care full data backup for Google Drive storage.")
                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
            }

            // Create chooser specifically giving priority to Google Drive or standard saving
            val chooser = Intent.createChooser(sendIntent, "Save Vehicle Care Data to Google Drive")
            activity.startActivity(chooser)

            Result.success("Exported $fileName. Choose Google Drive in the save dialog.")
        } catch (e: Exception) {
            Result.failure(e)
        }
    }
}

