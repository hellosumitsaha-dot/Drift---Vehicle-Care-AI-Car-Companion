package com.drift.vehiclecare.ui.navigation

sealed class Screen(val route: String) {
    data object Home : Screen("home")
    data object Services : Screen("services")
    data object Map : Screen("map")
    data object Reminders : Screen("reminders")
    data object FuelTracking : Screen("fuel")
    data object Profile : Screen("profile")
    data object Onboarding : Screen("onboarding")
}

