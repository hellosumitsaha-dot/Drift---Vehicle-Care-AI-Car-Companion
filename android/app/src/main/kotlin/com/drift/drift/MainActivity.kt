package com.drift.drift

import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.view.animation.PathInterpolator
import android.window.SplashScreenView
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var pendingSplashView: SplashScreenView? = null
    private var dismissRequested = false
    private var isSplashRemoved = false
    private val mainHandler = Handler(Looper.getMainLooper())

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            splashScreen.setOnExitAnimationListener { splashView ->
                pendingSplashView = splashView
                if (dismissRequested) {
                    runExitAnimation(splashView)
                } else {
                    // Safety fallback so splash never stalls indefinitely
                    mainHandler.postDelayed({
                        pendingSplashView?.let { runExitAnimation(it) }
                    }, 3500L)
                }
            }
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "drift/splash"
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "hasNativeSplash" -> {
                    result.success(Build.VERSION.SDK_INT >= Build.VERSION_CODES.S)
                }
                "dismiss" -> {
                    dismissRequested = true
                    val splashView = pendingSplashView
                    if (splashView != null) {
                        runExitAnimation(splashView)
                    }
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun runExitAnimation(splashView: SplashScreenView) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S || isSplashRemoved) return
        isSplashRemoved = true
        mainHandler.removeCallbacksAndMessages(null)

        val easeInOut = PathInterpolator(0.42f, 0f, 0.58f, 1f)

        splashView.iconView?.animate()
            ?.alpha(0f)
            ?.setDuration(200L)
            ?.setInterpolator(easeInOut)
            ?.start()

        splashView.animate()
            .alpha(0f)
            .setStartDelay(110L)
            .setDuration(480L)
            .setInterpolator(easeInOut)
            .withEndAction {
                splashView.remove()
                pendingSplashView = null
            }
            .start()
    }
}
