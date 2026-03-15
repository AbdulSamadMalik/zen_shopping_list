package com.example.shopping_list_flutter

import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import android.view.HapticFeedbackConstants
import androidx.annotation.RequiresApi


class MainActivity : FlutterActivity() {
    private val ANDROID_HAPTIC_CHANNEL = "com.example.shopping_list_flutter/android_haptic"

    @RequiresApi(Build.VERSION_CODES.UPSIDE_DOWN_CAKE)
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, ANDROID_HAPTIC_CHANNEL)
            .setMethodCallHandler { call, result ->
                if (call.method == "performHaptic") {
                    val type = call.argument<String>("type")
                    val view = window.decorView

                    val hapticType = when (type) {
                        "toggleOff" -> HapticFeedbackConstants.TOGGLE_OFF  // API 30+
                        "toggleOn" -> HapticFeedbackConstants.TOGGLE_ON   // API 30+
                        else -> null
                    }

                    if (hapticType != null) {
                        view.performHapticFeedback(hapticType)
                        result.success(null)
                    } else {
                        result.error("UNSUPPORTED", "Unknown haptic type", null)
                    }
                }
            }
    }
}

