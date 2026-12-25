package com.personal.expensetracker

import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private var smsChannels: SmsChannels? = null
    private var notificationChannels: NotificationChannels? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        useFastestRefreshRate()
    }

    /** Some phones hold apps at 60 Hz unless they ask for more. */
    private fun useFastestRefreshRate() {
        val screen = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            display
        } else {
            @Suppress("DEPRECATION")
            windowManager.defaultDisplay
        } ?: return
        val current = screen.mode
        val fastest = screen.supportedModes
            .filter {
                it.physicalWidth == current.physicalWidth && it.physicalHeight == current.physicalHeight
            }
            .maxByOrNull { it.refreshRate } ?: return
        window.attributes = window.attributes.apply { preferredDisplayModeId = fastest.modeId }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        smsChannels = SmsChannels(applicationContext, messenger)
        notificationChannels = NotificationChannels(applicationContext, messenger)
        SpendingNotifications(applicationContext).setAlarms()
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        smsChannels?.close()
        smsChannels = null
        notificationChannels?.close()
        notificationChannels = null
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
