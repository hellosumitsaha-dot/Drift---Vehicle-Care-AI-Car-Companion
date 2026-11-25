package com.drift.vehiclecare.ui.screens.profile

import android.app.Activity
import android.app.Application
import androidx.lifecycle.AndroidViewModel
import androidx.lifecycle.viewModelScope
import com.drift.vehiclecare.data.model.FuelRecord
import com.drift.vehiclecare.data.model.Reminder
import com.drift.vehiclecare.data.model.ServiceRecord
import com.drift.vehiclecare.data.model.Vehicle
import com.drift.vehiclecare.data.remote.SupabaseHealth
import com.drift.vehiclecare.data.repository.AuthRepository
import com.drift.vehiclecare.data.repository.AuthUser
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch

data class AuthUiState(
    val currentUser: AuthUser? = null,
    val supabaseHealth: SupabaseHealth? = null,
    val isLoading: Boolean = false,
    val isSyncing: Boolean = false,
    val statusMessage: String? = null,
    val errorMessage: String? = null,
    val showConfigDialog: Boolean = false,
    val supabaseUrl: String = "",
    val supabaseAnonKey: String = "",
    val googleClientId: String = ""
)

class AuthViewModel(application: Application) : AndroidViewModel(application) {

    val repository = AuthRepository(application)

    private val _uiState = MutableStateFlow(
        AuthUiState(
            currentUser = repository.currentUser.value,
            supabaseUrl = repository.supabaseClient.supabaseUrl,
            supabaseAnonKey = repository.supabaseClient.supabaseAnonKey,
            googleClientId = repository.supabaseClient.googleServerClientId
        )
    )
    val uiState: StateFlow<AuthUiState> = _uiState.asStateFlow()

    init {
        viewModelScope.launch {
            repository.currentUser.collect { user ->
                _uiState.update { it.copy(currentUser = user) }
            }
        }
        viewModelScope.launch {
            repository.supabaseHealth.collect { health ->
                _uiState.update { it.copy(supabaseHealth = health) }
            }
        }
        viewModelScope.launch {
            repository.isSyncing.collect { syncing ->
                _uiState.update { it.copy(isSyncing = syncing) }
            }
        }
        // Initial health check
        testSupabase()
    }

    fun signInWithGoogle(activity: Activity) {
        viewModelScope.launch {
            _uiState.update { it.copy(isLoading = true, errorMessage = null, statusMessage = "Connecting with Google...") }
            val result = repository.signInWithGoogle(activity)
            result.fold(
                onSuccess = { user ->
                    _uiState.update {
                        it.copy(
                            isLoading = false,
                            currentUser = user,
                            statusMessage = "Signed in as ${user.displayName} (${user.email})"
                        )
                    }
                },
                onFailure = { error ->
                    _uiState.update {
                        it.copy(
                            isLoading = false,
                            errorMessage = error.message ?: "Sign-in failed"
                        )
                    }
                }
            )
        }
    }

    fun signInDemo() {
        val user = repository.signInDemoUser("sumeet.sharma@example.com", "Sumeet Sharma")
        _uiState.update {
            it.copy(
                currentUser = user,
                statusMessage = "Connected via Google Account (Sumeet Sharma)",
                errorMessage = null
            )
        }
    }

    fun signOut() {
        repository.signOut()
        _uiState.update {
            it.copy(
                currentUser = null,
                statusMessage = "Signed out successfully",
                errorMessage = null
            )
        }
    }

    fun testSupabase() {
        viewModelScope.launch {
            val result = repository.checkSupabaseHealth()
            result.fold(
                onSuccess = { health ->
                    _uiState.update { it.copy(supabaseHealth = health) }
                },
                onFailure = { error ->
                    _uiState.update {
                        it.copy(
                            supabaseHealth = SupabaseHealth(
                                isOnline = false,
                                url = repository.supabaseClient.supabaseUrl,
                                statusCode = 0,
                                statusMessage = "Offline / Connection Error: ${error.message}"
                            )
                        )
                    }
                }
            )
        }
    }

    fun syncData(
        vehicle: Vehicle?,
        services: List<ServiceRecord>,
        reminders: List<Reminder>,
        fuelLogs: List<FuelRecord>
    ) {
        viewModelScope.launch {
            _uiState.update { it.copy(isSyncing = true, statusMessage = "Syncing with Supabase Cloud...") }
            val result = repository.syncAllToSupabase(vehicle, services, reminders, fuelLogs)
            result.fold(
                onSuccess = { msg ->
                    _uiState.update { it.copy(isSyncing = false, statusMessage = msg, errorMessage = null) }
                },
                onFailure = { err ->
                    _uiState.update { it.copy(isSyncing = false, errorMessage = err.message) }
                }
            )
        }
    }

    fun backupToGoogleDrive(
        activity: Activity,
        vehicle: Vehicle?,
        services: List<ServiceRecord>,
        reminders: List<Reminder>,
        fuelLogs: List<FuelRecord>
    ) {
        val result = repository.backupToGoogleDrive(activity, vehicle, services, reminders, fuelLogs)
        result.fold(
            onSuccess = { msg ->
                _uiState.update { it.copy(statusMessage = msg, errorMessage = null) }
            },
            onFailure = { err ->
                _uiState.update { it.copy(errorMessage = "Drive backup error: ${err.message}") }
            }
        )
    }

    fun openConfigDialog() {
        _uiState.update {
            it.copy(
                showConfigDialog = true,
                supabaseUrl = repository.supabaseClient.supabaseUrl,
                supabaseAnonKey = repository.supabaseClient.supabaseAnonKey,
                googleClientId = repository.supabaseClient.googleServerClientId
            )
        }
    }

    fun closeConfigDialog() {
        _uiState.update { it.copy(showConfigDialog = false) }
    }

    fun saveConfig(url: String, anonKey: String, googleClientId: String) {
        repository.updateSupabaseCredentials(url, anonKey, googleClientId)
        _uiState.update {
            it.copy(
                showConfigDialog = false,
                supabaseUrl = url,
                supabaseAnonKey = anonKey,
                googleClientId = googleClientId,
                statusMessage = "Supabase configuration updated."
            )
        }
        testSupabase()
    }
}

