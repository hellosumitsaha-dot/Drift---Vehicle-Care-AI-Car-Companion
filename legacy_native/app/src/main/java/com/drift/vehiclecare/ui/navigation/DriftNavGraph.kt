package com.drift.vehiclecare.ui.navigation

import androidx.compose.animation.core.CubicBezierEasing
import androidx.compose.animation.core.FastOutSlowInEasing
import androidx.compose.animation.core.animateDpAsState
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.animation.core.tween
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.padding
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.input.nestedscroll.NestedScrollConnection
import androidx.compose.ui.input.nestedscroll.NestedScrollSource
import androidx.compose.ui.input.nestedscroll.nestedScroll
import androidx.compose.ui.tooling.preview.Preview
import androidx.compose.ui.unit.dp
import androidx.navigation.NavGraph.Companion.findStartDestination
import androidx.navigation.NavHostController
import androidx.navigation.compose.NavHost
import androidx.navigation.compose.composable
import androidx.navigation.compose.currentBackStackEntryAsState
import androidx.navigation.compose.rememberNavController
import com.drift.vehiclecare.ui.components.DriftBottomNavBar
import com.drift.vehiclecare.ui.screens.fuel.FuelScreen
import com.drift.vehiclecare.ui.screens.home.HomeScreen
import com.drift.vehiclecare.ui.screens.map.MapScreen
import com.drift.vehiclecare.ui.screens.profile.ProfileScreen
import com.drift.vehiclecare.ui.screens.reminders.RemindersScreen
import com.drift.vehiclecare.ui.screens.services.ServicesScreen
import com.drift.vehiclecare.ui.theme.LowerContainerBg
import dev.chrisbanes.haze.HazeState
import dev.chrisbanes.haze.haze

@Composable
fun DriftNavGraph(
    modifier: Modifier = Modifier,
    navController: NavHostController = rememberNavController(),
    startDestination: String = Screen.Home.route
) {
    val navBackStackEntry by navController.currentBackStackEntryAsState()
    val currentRoute = navBackStackEntry?.destination?.route ?: startDestination
    val hazeState = remember { HazeState() }

    // Scroll state tracking for automatic slide down / slide up of bottom capsule
    var isBottomBarVisible by remember { mutableStateOf(true) }

    val nestedScrollConnection = remember {
        object : NestedScrollConnection {
            override fun onPreScroll(available: Offset, source: NestedScrollSource): Offset {
                val delta = available.y
                if (delta < -8f) {
                    // Scrolling down -> smoothly slide capsule down out of view
                    isBottomBarVisible = false
                } else if (delta > 8f) {
                    // Scrolling up -> smoothly slide capsule up back into original position
                    isBottomBarVisible = true
                }
                return Offset.Zero
            }
        }
    }

    val navigateTo: (String) -> Unit = { route ->
        isBottomBarVisible = true
        if (route != currentRoute) {
            navController.navigate(route) {
                popUpTo(navController.graph.findStartDestination().id) {
                    saveState = true
                }
                launchSingleTop = true
                restoreState = true
            }
        }
    }

    // Smooth Fast-Slow sliding animations for capsule translation & alpha
    val capsuleOffsetY by animateDpAsState(
        targetValue = if (isBottomBarVisible) 0.dp else 140.dp,
        animationSpec = tween(
            durationMillis = 350,
            easing = FastOutSlowInEasing
        ),
        label = "capsuleSlideY"
    )

    val capsuleAlpha by animateFloatAsState(
        targetValue = if (isBottomBarVisible) 1.0f else 0.0f,
        animationSpec = tween(
            durationMillis = 280,
            easing = FastOutSlowInEasing
        ),
        label = "capsuleAlpha"
    )

    val vignetteAlpha by animateFloatAsState(
        targetValue = if (isBottomBarVisible) 1.0f else 0.20f,
        animationSpec = tween(
            durationMillis = 350,
            easing = FastOutSlowInEasing
        ),
        label = "vignetteAlpha"
    )

    Box(
        modifier = modifier
            .fillMaxSize()
            .background(LowerContainerBg)
            .nestedScroll(nestedScrollConnection)
    ) {
        // Content and Vignette together as Haze source
        Box(
            modifier = Modifier
                .fillMaxSize()
                .haze(hazeState)
        ) {
            // Page Content Host with Smooth Fade Transitions (Fast-Slow Graph)
            NavHost(
                navController = navController,
                startDestination = startDestination,
                modifier = Modifier.fillMaxSize(),
            enterTransition = {
                fadeIn(
                    animationSpec = tween(
                        durationMillis = 280,
                        easing = FastOutSlowInEasing
                    )
                )
            },
            exitTransition = {
                fadeOut(
                    animationSpec = tween(
                        durationMillis = 280,
                        easing = FastOutSlowInEasing
                    )
                )
            },
            popEnterTransition = {
                fadeIn(
                    animationSpec = tween(
                        durationMillis = 280,
                        easing = FastOutSlowInEasing
                    )
                )
            },
            popExitTransition = {
                fadeOut(
                    animationSpec = tween(
                        durationMillis = 280,
                        easing = FastOutSlowInEasing
                    )
                )
            }
        ) {
            composable(Screen.Home.route) {
                HomeScreen(onNavigateToRoute = navigateTo)
            }
            composable(Screen.Map.route) {
                MapScreen(currentRoute = Screen.Map.route, onNavigateToRoute = navigateTo)
            }
            composable(Screen.Reminders.route) {
                RemindersScreen(currentRoute = Screen.Reminders.route, onNavigateToRoute = navigateTo)
            }
            composable(Screen.Profile.route) {
                ProfileScreen(currentRoute = Screen.Profile.route, onNavigateToRoute = navigateTo)
            }
            composable(Screen.Services.route) {
                ServicesScreen(currentRoute = Screen.Services.route, onNavigateToRoute = navigateTo)
            }
            composable(Screen.FuelTracking.route) {
                FuelScreen(currentRoute = Screen.FuelTracking.route, onNavigateToRoute = navigateTo)
            }
        }

        // Primary grey color vignette gradient feathering smoothly behind the floating capsule
        Box(
            modifier = Modifier
                .fillMaxWidth()
                .height(240.dp)
                .align(Alignment.BottomCenter)
                .alpha(vignetteAlpha)
                .background(
                    Brush.verticalGradient(
                        colors = listOf(
                            Color.Transparent,
                            LowerContainerBg.copy(alpha = 0.25f),
                            LowerContainerBg.copy(alpha = 0.65f),
                            LowerContainerBg.copy(alpha = 0.92f),
                            LowerContainerBg
                        )
                    )
                )
        )
    }

    // Persistent Floating Bottom Navigation Bar (STATIONARY & STABLE)
        // Automatically slides down out of view on scroll down, slides up on scroll up
        Box(
            modifier = Modifier
                .fillMaxWidth()
                .align(Alignment.BottomCenter)
                .navigationBarsPadding()
                .padding(bottom = 32.dp)
                .offset(y = capsuleOffsetY)
                .alpha(capsuleAlpha),
            contentAlignment = Alignment.Center
        ) {
            DriftBottomNavBar(
                currentRoute = currentRoute,
                onNavigate = navigateTo,
                hazeState = hazeState
            )
        }
    }
}

@Preview(showBackground = true, showSystemUi = true, device = "spec:width=411dp,height=891dp", backgroundColor = 0xFF000000)
@Composable
fun DriftNavGraphPreview() {
    DriftNavGraph(startDestination = Screen.Home.route)
}
