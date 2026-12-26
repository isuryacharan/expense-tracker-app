package com.personal.expensetracker

import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build
import androidx.core.app.NotificationCompat
import androidx.core.content.edit
import java.util.Calendar

private const val TODAY_CHANNEL = "today"
private const val REPORT_CHANNEL = "report"
private const val TODAY_ID = 1
private const val REPORT_ID = 2

/** The notifications, what the owner chose about them, and the alarms that keep them on time. */
internal class SpendingNotifications(private val context: Context) {
    private val saved = context.getSharedPreferences("notifications", Context.MODE_PRIVATE)
    private val manager = context.getSystemService(NotificationManager::class.java)

    val showsToday get() = saved.getBoolean("showsToday", false)
    private val sendsReport get() = saved.getBoolean("sendsReport", true)
    private val reportHour get() = saved.getInt("reportHour", 22)
    val isAllowed get() = manager.areNotificationsEnabled()

    /** Whether something on the phone shows today's spending all the time. */
    val followsToday get() = (showsToday && isAllowed) || TodayWidget.isPlaced(context)

    fun settings(): Map<String, Any> = mapOf(
        "showsToday" to showsToday,
        "sendsReport" to sendsReport,
        "reportHour" to reportHour,
        "isAllowed" to isAllowed,
        "wasAsked" to saved.getBoolean("wasAsked", false),
        "hasWidget" to TodayWidget.isPlaced(context),
        "canAddWidget" to TodayWidget.canBeAdded(context),
    )

    fun save(settings: Map<String, Any>) {
        saved.edit {
            putBoolean("showsToday", settings["showsToday"] as Boolean)
            putBoolean("sendsReport", settings["sendsReport"] as Boolean)
            putInt("reportHour", settings["reportHour"] as Int)
            putBoolean("wasAsked", settings["wasAsked"] as Boolean)
        }
        setAlarms()
    }

    fun showToday(text: Map<String, String>?) {
        if (text == null) return manager.cancel(TODAY_ID)
        val notification = builder(TODAY_CHANNEL, "Today’s spending", quiet = true, text)
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .setShowWhen(false)
            // Since Android 14 even a fixed notification can be swiped away. Then it comes back.
            .setDeleteIntent(alarmIntent(ScheduleReceiver.DISMISSED))
            .build()
        manager.notify(TODAY_ID, notification)
    }

    fun showReport(text: Map<String, String>) =
        manager.notify(
            REPORT_ID,
            builder(REPORT_CHANNEL, "Daily report", quiet = false, text).setAutoCancel(true).build()
        )

    private fun builder(
        channel: String,
        name: String,
        quiet: Boolean,
        text: Map<String, String>
    ): NotificationCompat.Builder {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val importance =
                if (quiet) NotificationManager.IMPORTANCE_LOW else NotificationManager.IMPORTANCE_DEFAULT
            manager.createNotificationChannel(
                NotificationChannel(channel, name, importance).apply { setShowBadge(!quiet) }
            )
        }
        val open = PendingIntent.getActivity(
            context,
            0,
            Intent(context, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        return NotificationCompat.Builder(context, channel)
            .setSmallIcon(R.drawable.ic_notification)
            .setColor(0xFF4A6CF0.toInt())
            .setContentTitle(text["title"])
            .setContentText(text["text"])
            .setStyle(NotificationCompat.BigTextStyle().bigText(text["text"]))
            .setCategory(Notification.CATEGORY_STATUS)
            .setPriority(if (quiet) NotificationCompat.PRIORITY_LOW else NotificationCompat.PRIORITY_DEFAULT)
            // On a lock screen that hides private content, the amounts stay hidden.
            .setVisibility(NotificationCompat.VISIBILITY_PRIVATE)
            .setContentIntent(open)
    }

    /** Alarms are lost when the phone restarts and wrong when its clock changes. */
    fun setAlarms() {
        setAlarm(ScheduleReceiver.REPORT, sendsReport, nextTime(reportHour))
        // Today's spending starts again at zero.
        setAlarm(ScheduleReceiver.MIDNIGHT, followsToday, nextTime(0))
    }

    private fun setAlarm(action: String, isOn: Boolean, time: Long) {
        val alarms = context.getSystemService(AlarmManager::class.java)
        val intent = alarmIntent(action)
        when {
            !isOn -> alarms.cancel(intent)
            Build.VERSION.SDK_INT < Build.VERSION_CODES.S || alarms.canScheduleExactAlarms() ->
                alarms.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, time, intent)
            else -> alarms.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, time, intent)
        }
    }

    private fun alarmIntent(action: String) = PendingIntent.getBroadcast(
        context,
        0,
        Intent(context, ScheduleReceiver::class.java).setAction(action),
        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
    )

    private fun nextTime(hour: Int): Long {
        val time = Calendar.getInstance().apply {
            set(Calendar.HOUR_OF_DAY, hour)
            set(Calendar.MINUTE, 0)
            set(Calendar.SECOND, 0)
            set(Calendar.MILLISECOND, 0)
        }
        if (time.timeInMillis <= System.currentTimeMillis()) time.add(Calendar.DAY_OF_MONTH, 1)
        return time.timeInMillis
    }
}
