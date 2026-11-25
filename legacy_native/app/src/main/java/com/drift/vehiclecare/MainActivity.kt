package com.drift.vehiclecare

import android.content.Intent
import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.material3.Surface
import androidx.compose.runtime.mutableStateOf
import androidx.compose.ui.Modifier
import com.drift.vehiclecare.ui.navigation.DriftNavGraph
import com.drift.vehiclecare.ui.navigation.Screen
import com.drift.vehiclecare.ui.theme.DriftTheme
import com.drift.vehiclecare.ui.theme.LowerContainerBg

class MainActivity : ComponentActivity() {
    private val startRouteState = mutableStateOf(Screen.Home.route)

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge()
        intent?.getStringExtra("start_route")?.let { startRouteState.value = it }
        setContent {
            DriftTheme {
                Surface(
                    modifier = Modifier.fillMaxSize(),
                    color = LowerContainerBg
                ) {
                    DriftNavGraph(startDestination = startRouteState.value)
                }
            }
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        intent.getStringExtra("start_route")?.let { startRouteState.value = it }
    }
}

