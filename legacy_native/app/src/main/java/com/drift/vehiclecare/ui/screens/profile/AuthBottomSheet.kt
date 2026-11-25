package com.drift.vehiclecare.ui.screens.profile

import android.app.Activity
import androidx.compose.animation.AnimatedVisibility
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.CheckCircle
import androidx.compose.material.icons.filled.Sync
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.Icon
import androidx.compose.material3.ModalBottomSheet
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.rememberModalBottomSheetState
import androidx.compose.runtime.Composable
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.drift.vehiclecare.R
import com.drift.vehiclecare.data.model.FuelRecord
import com.drift.vehiclecare.data.model.Reminder
import com.drift.vehiclecare.data.model.ServiceRecord
import com.drift.vehiclecare.data.model.Vehicle
import com.drift.vehiclecare.ui.theme.DriftCanvasDark
import com.drift.vehiclecare.ui.theme.DriftSurfaceCard
import com.drift.vehiclecare.ui.theme.DriftSurfaceCardBorder
import com.drift.vehiclecare.ui.theme.DriftSurfaceElevated
import com.drift.vehiclecare.ui.theme.DriftSurfaceElevatedBorder
import com.drift.vehiclecare.ui.theme.EmeraldBadgeBg
import com.drift.vehiclecare.ui.theme.EmeraldBadgeBorder
import com.drift.vehiclecare.ui.theme.EmeraldBadgeText
import com.drift.vehiclecare.ui.theme.EmeraldPrimary
import com.drift.vehiclecare.ui.theme.InterBody
import com.drift.vehiclecare.ui.theme.LowerContainerBg
import com.drift.vehiclecare.ui.theme.PillBg
import com.drift.vehiclecare.ui.theme.PillText
import com.drift.vehiclecare.ui.theme.PoppinsHeading
import com.drift.vehiclecare.ui.theme.SubtitleGrey
import com.drift.vehiclecare.ui.theme.TextDark
import com.drift.vehiclecare.ui.theme.TextMuted
import com.drift.vehiclecare.ui.theme.TextPrimary
import com.drift.vehiclecare.ui.theme.TextSecondary
import com.drift.vehiclecare.ui.theme.TextWhite
import com.drift.vehiclecare.ui.theme.UberActionCircleBg
import com.drift.vehiclecare.ui.theme.UberSurfaceCard
import com.drift.vehiclecare.ui.theme.UberSurfaceCardBorder

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun AuthBottomSheet(
    authViewModel: AuthViewModel,
    vehicle: Vehicle?,
    services: List<ServiceRecord>,
    reminders: List<Reminder>,
    fuelLogs: List<FuelRecord>,
    onDismiss: () -> Unit
) {
    val state by authViewModel.uiState.collectAsState()
    val context = LocalContext.current
    val activity = context as? Activity
    val sheetState = rememberModalBottomSheetState(skipPartiallyExpanded = true)

    ModalBottomSheet(
        onDismissRequest = onDismiss,
        sheetState = sheetState,
        containerColor = LowerContainerBg,
        scrimColor = Color.Black.copy(alpha = 0.75f),
        shape = RoundedCornerShape(topStart = 28.dp, topEnd = 28.dp)
    ) {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .padding(horizontal = 24.dp)
                .padding(bottom = 36.dp)
                .verticalScroll(rememberScrollState()),
            horizontalAlignment = Alignment.CenterHorizontally
        ) {
            // App Logo Branding
            Box(
                modifier = Modifier
                    .size(68.dp)
                    .clip(RoundedCornerShape(18.dp))
                    .background(DriftSurfaceElevated)
                    .border(1.dp, DriftSurfaceCardBorder, RoundedCornerShape(18.dp)),
                contentAlignment = Alignment.Center
            ) {
                Image(
                    painter = painterResource(id = R.drawable.app_logo),
                    contentDescription = "Drift App Logo",
                    modifier = Modifier.size(64.dp)
                )
            }

            Spacer(modifier = Modifier.height(14.dp))

            Text(
                text = "Google Account & Backup",
                fontFamily = PoppinsHeading,
                fontWeight = FontWeight.Bold,
                fontSize = 20.sp,
                color = TextWhite
            )

            Spacer(modifier = Modifier.height(2.dp))

            Text(
                text = "Sign in with Google to backup & sync your vehicle data",
                fontFamily = InterBody,
                fontSize = 12.sp,
                color = TextSecondary,
                textAlign = TextAlign.Center
            )

            Spacer(modifier = Modifier.height(20.dp))

            // Status or Error banner
            AnimatedVisibility(visible = state.errorMessage != null) {
                Surface(
                    shape = RoundedCornerShape(12.dp),
                    color = Color(0xFF2E1418),
                    border = BorderStroke(1.dp, Color(0xFF5C1E26)),
                    modifier = Modifier
                        .fillMaxWidth()
                        .padding(bottom = 12.dp)
                ) {
                    Text(
                        text = state.errorMessage ?: "",
                        color = Color(0xFFEF4444),
                        fontSize = 12.sp,
                        fontFamily = InterBody,
                        modifier = Modifier.padding(12.dp)
                    )
                }
            }

            AnimatedVisibility(visible = state.statusMessage != null && state.errorMessage == null) {
                Surface(
                    shape = RoundedCornerShape(12.dp),
                    color = Color(0xFF11261B),
                    border = BorderStroke(1.dp, Color(0xFF1A432C)),
                    modifier = Modifier
                        .fillMaxWidth()
                        .padding(bottom = 12.dp)
                ) {
                    Text(
                        text = state.statusMessage ?: "",
                        color = Color(0xFF34D37A),
                        fontSize = 12.sp,
                        fontFamily = InterBody,
                        modifier = Modifier.padding(12.dp)
                    )
                }
            }

            // USER SIGNED IN CARD
            if (state.currentUser != null) {
                val user = state.currentUser!!
                Surface(
                    shape = RoundedCornerShape(18.dp),
                    color = DriftSurfaceCard,
                    border = BorderStroke(1.dp, DriftSurfaceCardBorder),
                    modifier = Modifier.fillMaxWidth()
                ) {
                    Column(modifier = Modifier.padding(18.dp)) {
                        Row(
                            verticalAlignment = Alignment.CenterVertically,
                            modifier = Modifier.fillMaxWidth()
                        ) {
                            Box(
                                modifier = Modifier
                                    .size(46.dp)
                                    .clip(CircleShape)
                                    .background(Color(0xFF11261B))
                                    .border(1.dp, Color(0xFF1A432C), CircleShape),
                                contentAlignment = Alignment.Center
                            ) {
                                Text(
                                    text = user.displayName.take(1).uppercase(),
                                    fontFamily = PoppinsHeading,
                                    fontSize = 20.sp,
                                    fontWeight = FontWeight.Bold,
                                    color = Color(0xFF34D37A)
                                )
                            }

                            Spacer(modifier = Modifier.width(12.dp))

                            Column(modifier = Modifier.weight(1f)) {
                                Text(
                                    text = user.displayName,
                                    fontFamily = PoppinsHeading,
                                    fontWeight = FontWeight.SemiBold,
                                    fontSize = 16.sp,
                                    color = TextWhite
                                )
                                Text(
                                    text = user.email,
                                    fontFamily = InterBody,
                                    fontSize = 12.sp,
                                    color = TextSecondary
                                )
                            }

                            Icon(
                                imageVector = Icons.Default.CheckCircle,
                                contentDescription = "Active",
                                tint = EmeraldPrimary,
                                modifier = Modifier.size(20.dp)
                            )
                        }

                        Spacer(modifier = Modifier.height(14.dp))

                        // Sync State Details
                        Row(
                            modifier = Modifier.fillMaxWidth(),
                            horizontalArrangement = Arrangement.SpaceBetween,
                            verticalAlignment = Alignment.CenterVertically
                        ) {
                            Text(
                                text = "Last Synced",
                                fontSize = 12.sp,
                                color = TextSecondary,
                                fontFamily = InterBody
                            )
                            Text(
                                text = user.lastSyncedAt ?: "Live Active",
                                fontSize = 12.sp,
                                color = Color(0xFF34D37A),
                                fontFamily = InterBody,
                                fontWeight = FontWeight.SemiBold
                            )
                        }

                        Spacer(modifier = Modifier.height(16.dp))

                        // Action Buttons: Sync Now & Sign Out
                        Row(
                            modifier = Modifier.fillMaxWidth(),
                            horizontalArrangement = Arrangement.spacedBy(10.dp)
                        ) {
                            Button(
                                onClick = {
                                    authViewModel.syncData(vehicle, services, reminders, fuelLogs)
                                },
                                enabled = !state.isSyncing,
                                colors = ButtonDefaults.buttonColors(containerColor = EmeraldPrimary),
                                shape = RoundedCornerShape(12.dp),
                                modifier = Modifier
                                    .weight(1.1f)
                                    .height(44.dp)
                            ) {
                                if (state.isSyncing) {
                                    CircularProgressIndicator(
                                        modifier = Modifier.size(16.dp),
                                        color = TextDark,
                                        strokeWidth = 2.dp
                                    )
                                } else {
                                    Row(verticalAlignment = Alignment.CenterVertically) {
                                        Icon(
                                            imageVector = Icons.Default.Sync,
                                            contentDescription = null,
                                            tint = TextDark,
                                            modifier = Modifier.size(16.dp)
                                        )
                                        Spacer(modifier = Modifier.width(6.dp))
                                        Text(
                                            text = "Sync All Records",
                                            color = TextDark,
                                            fontWeight = FontWeight.Bold,
                                            fontSize = 12.sp
                                        )
                                    }
                                }
                            }

                            Button(
                                onClick = { authViewModel.signOut() },
                                shape = RoundedCornerShape(12.dp),
                                colors = ButtonDefaults.buttonColors(
                                    containerColor = Color(0xFFDC2626),
                                    contentColor = Color.White
                                ),
                                modifier = Modifier
                                    .weight(0.9f)
                                    .height(44.dp)
                            ) {
                                Text(
                                    text = "Sign Out",
                                    color = Color.White,
                                    fontWeight = FontWeight.Bold,
                                    fontSize = 13.sp
                                )
                            }
                        }

                        Spacer(modifier = Modifier.height(10.dp))

                        // Google Drive Cloud Backup Button (Text only, no icon)
                        Button(
                            onClick = {
                                if (activity != null) {
                                    authViewModel.backupToGoogleDrive(activity, vehicle, services, reminders, fuelLogs)
                                }
                            },
                            colors = ButtonDefaults.buttonColors(containerColor = DriftSurfaceElevated),
                            border = BorderStroke(1.dp, DriftSurfaceElevatedBorder),
                            shape = RoundedCornerShape(12.dp),
                            modifier = Modifier
                                .fillMaxWidth()
                                .height(44.dp)
                        ) {
                            Text(
                                text = "Save Data in Google Drive",
                                color = TextWhite,
                                fontFamily = InterBody,
                                fontWeight = FontWeight.SemiBold,
                                fontSize = 13.sp
                            )
                        }
                    }
                }
            } else {
                // USER NOT SIGNED IN: GOOGLE SIGN-IN CARD (ONLY 2 OPTIONS: GOOGLE SIGN-IN & DRIVE SYNC)
                Surface(
                    shape = RoundedCornerShape(18.dp),
                    color = DriftSurfaceCard,
                    border = BorderStroke(1.dp, DriftSurfaceCardBorder),
                    modifier = Modifier.fillMaxWidth()
                ) {
                    Column(
                        modifier = Modifier.padding(18.dp),
                        horizontalAlignment = Alignment.CenterHorizontally
                    ) {
                        Text(
                            text = "Backup & Cloud Sync",
                            fontFamily = PoppinsHeading,
                            fontWeight = FontWeight.SemiBold,
                            fontSize = 15.sp,
                            color = TextWhite
                        )
                        Spacer(modifier = Modifier.height(4.dp))
                        Text(
                            text = "Connect with Google to securely store and sync your vehicle services, fuel records and documents.",
                            fontFamily = InterBody,
                            fontSize = 12.sp,
                            color = TextSecondary,
                            textAlign = TextAlign.Center
                        )

                        Spacer(modifier = Modifier.height(18.dp))

                        // OPTION 1: OFFICIAL GOOGLE SIGN-IN BUTTON
                        Button(
                            onClick = {
                                if (activity != null) {
                                    authViewModel.signInWithGoogle(activity)
                                }
                            },
                            enabled = !state.isLoading,
                            colors = ButtonDefaults.buttonColors(containerColor = Color.White),
                            shape = RoundedCornerShape(14.dp),
                            modifier = Modifier
                                .fillMaxWidth()
                                .height(48.dp)
                        ) {
                            if (state.isLoading) {
                                CircularProgressIndicator(
                                    modifier = Modifier.size(20.dp),
                                    color = Color.Black,
                                    strokeWidth = 2.dp
                                )
                            } else {
                                Row(
                                    verticalAlignment = Alignment.CenterVertically,
                                    horizontalArrangement = Arrangement.Center
                                ) {
                                    Image(
                                        painter = painterResource(id = R.drawable.ic_google),
                                        contentDescription = "Google Logo",
                                        modifier = Modifier.size(20.dp)
                                    )
                                    Spacer(modifier = Modifier.width(10.dp))
                                    Text(
                                        text = "Continue with Google",
                                        color = Color.Black,
                                        fontFamily = InterBody,
                                        fontWeight = FontWeight.Bold,
                                        fontSize = 13.sp
                                    )
                                }
                            }
                        }

                        Spacer(modifier = Modifier.height(10.dp))

                        // OPTION 2: GOOGLE DRIVE BACKUP BUTTON (Text only, no icon)
                        OutlinedButton(
                            onClick = {
                                if (activity != null) {
                                    authViewModel.backupToGoogleDrive(activity, vehicle, services, reminders, fuelLogs)
                                }
                            },
                            shape = RoundedCornerShape(14.dp),
                            border = BorderStroke(1.dp, DriftSurfaceElevatedBorder),
                            colors = ButtonDefaults.outlinedButtonColors(containerColor = DriftSurfaceElevated),
                            modifier = Modifier
                                .fillMaxWidth()
                                .height(46.dp)
                        ) {
                            Text(
                                text = "Save Data in Google Drive",
                                color = TextWhite,
                                fontFamily = InterBody,
                                fontWeight = FontWeight.SemiBold,
                                fontSize = 13.sp
                            )
                        }
                    }
                }
            }
        }
    }
}
