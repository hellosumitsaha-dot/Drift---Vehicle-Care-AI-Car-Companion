package com.drift.vehiclecare.ui.screens.reminders

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.drift.vehiclecare.data.model.Reminder
import com.drift.vehiclecare.data.model.ReminderCategory
import com.drift.vehiclecare.data.repository.MockVehicleRepository
import com.drift.vehiclecare.data.repository.VehicleRepository
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.combine
import kotlinx.coroutines.launch
import java.util.UUID

class RemindersViewModel(
    private val repository: VehicleRepository = MockVehicleRepository()
) : ViewModel() {

    private val _selectedFilter = MutableStateFlow("All")
    private val _showDialog = MutableStateFlow(false)
    private val _editingReminder = MutableStateFlow<Reminder?>(null)

    private val _uiState = MutableStateFlow<RemindersUiState>(RemindersUiState.Loading)
    val uiState: StateFlow<RemindersUiState> = _uiState.asStateFlow()

    init {
        loadReminders()
    }

    private fun loadReminders() {
        viewModelScope.launch {
            combine(
                repository.getAllReminders(),
                _selectedFilter,
                _showDialog,
                _editingReminder
            ) { allReminders, filter, showDialog, editing ->
                val active = allReminders.count { !it.isCompleted }
                val completed = allReminders.count { it.isCompleted }

                val filtered = when (filter) {
                    "Upcoming" -> allReminders.filter { !it.isCompleted }
                    "Completed" -> allReminders.filter { it.isCompleted }
                    "Documents" -> allReminders.filter {
                        it.category == ReminderCategory.INSURANCE || it.category == ReminderCategory.PUC
                    }
                    else -> allReminders
                }

                RemindersUiState.Success(
                    reminders = filtered,
                    activeCount = active,
                    completedCount = completed,
                    selectedFilter = filter,
                    showAddEditDialog = showDialog,
                    editingReminder = editing
                )
            }.collect { state ->
                _uiState.value = state
            }
        }
    }

    fun selectFilter(filter: String) {
        _selectedFilter.value = filter
    }

    fun toggleComplete(reminderId: String) {
        viewModelScope.launch {
            repository.toggleReminderStatus(reminderId)
        }
    }

    fun openAddReminderDialog() {
        _editingReminder.value = null
        _showDialog.value = true
    }

    fun openEditReminderDialog(reminder: Reminder) {
        _editingReminder.value = reminder
        _showDialog.value = true
    }

    fun closeDialog() {
        _showDialog.value = false
        _editingReminder.value = null
    }

    fun saveReminder(
        title: String,
        description: String,
        date: String,
        time: String,
        category: ReminderCategory
    ) {
        viewModelScope.launch {
            val current = _editingReminder.value
            if (current != null) {
                repository.updateReminder(
                    current.copy(
                        title = title,
                        description = description,
                        dueDate = date,
                        dueTime = time,
                        category = category
                    )
                )
            } else {
                repository.addReminder(
                    Reminder(
                        id = UUID.randomUUID().toString(),
                        vehicleId = "veh_001",
                        title = title,
                        description = description,
                        dueDate = date,
                        dueTime = time,
                        category = category,
                        isCompleted = false
                    )
                )
            }
            closeDialog()
        }
    }

    fun deleteReminder(reminderId: String) {
        viewModelScope.launch {
            repository.deleteReminder(reminderId)
        }
    }
}

