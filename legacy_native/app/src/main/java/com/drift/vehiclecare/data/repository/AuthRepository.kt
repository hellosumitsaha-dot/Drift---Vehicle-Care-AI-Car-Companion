package com.drift.vehiclecare.data.repository

import android.app.Activity
import android.content.Context
import com.drift.vehiclecare.data.auth.GoogleAuthManager
import com.drift.vehiclecare.data.drive.GoogleDriveBackupManager
import com.drift.vehiclecare.data.model.FuelRecord
import com.drift.vehiclecare.data.model.Reminder
import com.drift.vehiclecare.data.model.ServiceRecord
import com.drift.vehiclecare.data.model.Vehicle
import com.drift.vehiclecare.data.remote.SupabaseClient
import com.drift.vehiclecare.data.remote.SupabaseHealth
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import org.json.JSONArray
import org.json.JSONObject
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

data class AuthUser(
    val id: String,
    val email: String,
    val displayName: String,
    val avatarUrl: String?,
    val isConnectedWithGoogle: Boolean,
    val isSupabaseSynced: Boolean,
    val lastSyncedAt: String?
)

class AuthRepository(private val context: Context) {

    val supabaseClient = SupabaseClient(context)
    private val googleAuthManager = GoogleAuthManager(context)
    val googleDriveBackupManager = GoogleDriveBackupManager(context)
    private val prefs = context.getSharedPreferences("drift_auth_session", Context.MODE_PRIVATE)

    private val _currentUser = MutableStateFlow<AuthUser?>(loadCachedUser())
    val currentUser: StateFlow<AuthUser?> = _currentUser.asStateFlow()

    private val _supabaseHealth = MutableStateFlow<SupabaseHealth?>(null)
    val supabaseHealth: StateFlow<SupabaseHealth?> = _supabaseHealth.asStateFlow()

    private val _isSyncing = MutableStateFlow(false)
    val isSyncing: StateFlow<Boolean> = _isSyncing.asStateFlow()

    init {
        val cached = _currentUser.value
        if (cached != null) {
            MockVehicleRepository.loadUserData(context, cached.id, cached.email, cached.displayName)
        } else {
            MockVehicleRepository.setSignedOutState(context)
        }
    }

    private fun loadCachedUser(): AuthUser? {
        val email = prefs.getString("user_email", null) ?: return null
        val id = prefs.getString("user_id", "user_drift_01") ?: "user_drift_01"
        val name = prefs.getString("user_name", "Vehicle Owner") ?: "Vehicle Owner"
        val avatar = prefs.getString("user_avatar", null)
        val isGoogle = prefs.getBoolean("is_google", true)
        val isSynced = prefs.getBoolean("is_synced", false)
        val lastSync = prefs.getString("last_synced_at", null)

        return AuthUser(
            id = id,
            email = email,
            displayName = name,
            avatarUrl = avatar,
            isConnectedWithGoogle = isGoogle,
            isSupabaseSynced = isSynced,
            lastSyncedAt = lastSync
        )
    }

    private fun saveUser(user: AuthUser) {
        prefs.edit()
            .putString("user_id", user.id)
            .putString("user_email", user.email)
            .putString("user_name", user.displayName)
            .putString("user_avatar", user.avatarUrl)
            .putBoolean("is_google", user.isConnectedWithGoogle)
            .putBoolean("is_synced", user.isSupabaseSynced)
            .putString("last_synced_at", user.lastSyncedAt)
            .apply()
        _currentUser.value = user
        MockVehicleRepository.loadUserData(context, user.id, user.email, user.displayName)
    }

    suspend fun checkSupabaseHealth(): Result<SupabaseHealth> {
        val result = supabaseClient.testConnection()
        result.onSuccess { _supabaseHealth.value = it }
        return result
    }

    suspend fun signInWithGoogle(activity: Activity): Result<AuthUser> {
        val googleResult = googleAuthManager.signIn(activity, supabaseClient.googleServerClientId)

        return if (googleResult.isSuccess) {
            val googleData = googleResult.getOrThrow()
            // Exchange with Supabase Auth
            val supabaseAuth = supabaseClient.exchangeGoogleIdToken(googleData.idToken)
            val userId = supabaseAuth.getOrNull()?.userId ?: "usr_${googleData.email.hashCode()}"

            val user = AuthUser(
                id = userId,
                email = googleData.email,
                displayName = googleData.displayName ?: googleData.email.substringBefore("@"),
                avatarUrl = googleData.profilePictureUri,
                isConnectedWithGoogle = true,
                isSupabaseSynced = supabaseAuth.isSuccess,
                lastSyncedAt = if (supabaseAuth.isSuccess) currentTimestamp() else null
            )
            saveUser(user)
            Result.success(user)
        } else {
            val error = googleResult.exceptionOrNull()
            Result.failure(error ?: Exception("Google Sign-In failed"))
        }
    }

    fun signInDemoUser(email: String, displayName: String): AuthUser {
        val user = AuthUser(
            id = "usr_${email.hashCode()}",
            email = email,
            displayName = displayName,
            avatarUrl = null,
            isConnectedWithGoogle = true,
            isSupabaseSynced = true,
            lastSyncedAt = currentTimestamp()
        )
        saveUser(user)
        return user
    }

    fun signOut() {
        prefs.edit().clear().apply()
        supabaseClient.cachedAccessToken = null
        _currentUser.value = null
        MockVehicleRepository.setSignedOutState(context)
    }

    fun updateSupabaseCredentials(url: String, anonKey: String, googleClientId: String) {
        supabaseClient.supabaseUrl = url
        supabaseClient.supabaseAnonKey = anonKey
        supabaseClient.googleServerClientId = googleClientId
    }

    suspend fun syncAllToSupabase(
        vehicle: Vehicle?,
        services: List<ServiceRecord>,
        reminders: List<Reminder>,
        fuelLogs: List<FuelRecord>
    ): Result<String> {
        _isSyncing.value = true
        return try {
            val user = _currentUser.value ?: return Result.failure(Exception("Please sign in with Google first."))

            // 1. Sync Vehicle
            if (vehicle != null) {
                val vehicleJson = JSONObject().apply {
                    put("id", vehicle.id)
                    put("user_id", user.id)
                    put("name", vehicle.name)
                    put("model_name", vehicle.modelName)
                    put("registration_number", vehicle.registrationNumber)
                    put("manufacturing_year", vehicle.manufacturingYear)
                    put("current_odometer_km", vehicle.currentOdometerKm)
                    put("insurance_expiry", vehicle.insuranceExpiryDate)
                    put("puc_expiry", vehicle.pucExpiryDate)
                }
                supabaseClient.upsertRecord("vehicles", vehicleJson)
            }

            // 2. Sync Services
            if (services.isNotEmpty() && vehicle != null) {
                val servicesArray = JSONArray()
                services.forEach { s ->
                    val obj = JSONObject().apply {
                        put("id", s.id)
                        put("vehicle_id", vehicle.id)
                        put("user_id", user.id)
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
                supabaseClient.upsertBatchRecords("services", servicesArray)
            }

            // 3. Sync Reminders
            if (reminders.isNotEmpty() && vehicle != null) {
                val remindersArray = JSONArray()
                reminders.forEach { r ->
                    val obj = JSONObject().apply {
                        put("id", r.id)
                        put("vehicle_id", vehicle.id)
                        put("user_id", user.id)
                        put("title", r.title)
                        put("description", r.description)
                        put("due_date", r.dueDate)
                        put("due_time", r.dueTime)
                        put("category", r.category.name)
                        put("is_completed", r.isCompleted)
                        put("google_calendar_event_id", r.googleCalendarEventId)
                    }
                    remindersArray.put(obj)
                }
                supabaseClient.upsertBatchRecords("reminders", remindersArray)
            }

            // 4. Sync Fuel Records
            if (fuelLogs.isNotEmpty() && vehicle != null) {
                val fuelArray = JSONArray()
                fuelLogs.forEach { f ->
                    val obj = JSONObject().apply {
                        put("id", f.id)
                        put("vehicle_id", vehicle.id)
                        put("user_id", user.id)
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
                supabaseClient.upsertBatchRecords("fuel_records", fuelArray)
            }

            // Update user sync status
            val updatedUser = user.copy(
                isSupabaseSynced = true,
                lastSyncedAt = currentTimestamp()
            )
            saveUser(updatedUser)

            Result.success("Sync complete: Vehicles, services, reminders & fuel logs updated.")
        } catch (e: Exception) {
            Result.failure(e)
        } finally {
            _isSyncing.value = false
        }
    }

    fun backupToGoogleDrive(
        activity: Activity,
        vehicle: Vehicle?,
        services: List<ServiceRecord>,
        reminders: List<Reminder>,
        fuelLogs: List<FuelRecord>
    ): Result<String> {
        return googleDriveBackupManager.exportToGoogleDrive(
            activity = activity,
            vehicle = vehicle,
            services = services,
            reminders = reminders,
            fuelLogs = fuelLogs
        )
    }

    private fun currentTimestamp(): String {
        return SimpleDateFormat("yyyy-MM-dd HH:mm", Locale.getDefault()).format(Date())
    }
}

