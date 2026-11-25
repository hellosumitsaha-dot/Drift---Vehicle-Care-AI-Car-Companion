package com.drift.vehiclecare.ui.components

import androidx.compose.foundation.Image
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.padding
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.unit.dp
import com.drift.vehiclecare.R

/**
 * Central vehicle presentation occupying the upper section.
 * Replaces the wireframe placeholder "Car Picture here" with a high-end,
 * studio side-view silhouette render of the vehicle with responsive scaling.
 */
@Composable
fun VehiclePresentation(
    modifier: Modifier = Modifier
) {
    Box(
        modifier = modifier.fillMaxSize(),
        contentAlignment = Alignment.Center
    ) {
        Image(
            painter = painterResource(id = R.drawable.car_display),
            contentDescription = "Vehicle Profile Presentation",
            modifier = Modifier
                .fillMaxSize()
                .padding(horizontal = 8.dp),
            contentScale = ContentScale.Fit
        )
    }
}
