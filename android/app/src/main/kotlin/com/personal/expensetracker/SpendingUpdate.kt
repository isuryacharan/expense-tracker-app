package com.personal.expensetracker

import android.app.job.JobInfo
import android.app.job.JobParameters
import android.app.job.JobScheduler
import android.app.job.JobService
import android.content.BroadcastReceiver
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.PersistableBundle
import android.provider.Telephony.Sms.Intents
import io.flutter.FlutterInjector
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.dart.DartExecutor.DartEntrypoint
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors

private const val REPORT_DAY = "reportDayMs"
private const val SMS_ARRIVED = "smsArrivedMs"
private const val LONGEST_UPDATE_MS = 90_000L

/** Android starts this for every SMS, even when the app is closed. Never reads the message. */
internal class SmsArrivedReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != Intents.SMS_RECEIVED_ACTION) return
        // The report reads the inbox itself.
        if (!SpendingNotifications(context).followsToday) return
        SpendingJob.schedule(context, SMS_ARRIVED, System.currentTimeMillis())
    }
}

/** The app's own alarms, and the moments when Android forgets them. */
internal class ScheduleReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val notifications = SpendingNotifications(context)
        if (intent.action != DISMISSED) notifications.setAlarms()
        if (intent.action == REPORT) {
            if (notifications.isAllowed) {
                SpendingJob.schedule(context, REPORT_DAY, System.currentTimeMillis())
            }
        } else if (notifications.followsToday) {
            SpendingJob.schedule(context, null, 0)
        }
    }

    companion object {
        const val REPORT = "com.personal.expensetracker.REPORT"
        const val MIDNIGHT = "com.personal.expensetracker.MIDNIGHT"
        const val DISMISSED = "com.personal.expensetracker.DISMISSED"
    }
}

/** Gives an update the time that a receiver doesn't have. */
internal class SpendingJob : JobService() {
    override fun onStartJob(params: JobParameters): Boolean {
        val request = listOf(REPORT_DAY, SMS_ARRIVED)
            .filter(params.extras::containsKey)
            .associateWith(params.extras::getLong)
        SpendingUpdate.run(applicationContext, request) { jobFinished(params, false) }
        return true
    }

    // The update finishes by itself. Stopping it halfway would not save anything.
    override fun onStopJob(params: JobParameters) = false

    companion object {
        fun schedule(context: Context, key: String?, time: Long) {
            val jobs = context.getSystemService(JobScheduler::class.java)
            fun job(isExpedited: Boolean): JobInfo {
                // A job replaces a waiting one with the same id, which must not lose its reason.
                val id = when (key) {
                    SMS_ARRIVED -> 1
                    REPORT_DAY -> 2
                    else -> 3
                }
                val builder = JobInfo.Builder(id, ComponentName(context, SpendingJob::class.java))
                if (key != null) {
                    builder.setExtras(PersistableBundle().apply { putLong(key, time) })
                }
                if (isExpedited && Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                    builder.setExpedited(true)
                } else {
                    builder.setOverrideDeadline(0)
                }
                return builder.build()
            }
            // Android limits how much expedited work an app may do.
            if (jobs.schedule(job(true)) != JobScheduler.RESULT_SUCCESS) jobs.schedule(job(false))
        }
    }
}

/** Runs one update at a time, in the open app or else in backgroundMain of lib/main.dart. */
internal object SpendingUpdate {
    private class Work(val request: Map<String, Long>, val onDone: () -> Unit)

    private val main = Handler(Looper.getMainLooper())
    private val waiting = ArrayDeque<Work>()
    private var current: Work? = null
    private var engine: FlutterEngine? = null
    private var sms: SmsChannels? = null
    private var notifications: NotificationChannels? = null
    private val giveUp = Runnable { finish() }

    /** The open app, while it can do updates itself. */
    var app: MethodChannel? = null

    val request get() = current?.request.orEmpty()

    fun run(context: Context, request: Map<String, Long>, onDone: () -> Unit) {
        waiting.add(Work(request, onDone))
        if (current == null) next(context)
    }

    private fun next(context: Context) {
        val work = if (waiting.isEmpty()) return else waiting.removeAt(0)
        current = Work(work.request) {
            work.onDone()
            next(context)
        }
        main.postDelayed(giveUp, LONGEST_UPDATE_MS)
        val app = app
        if (app == null) return startEngine(context)
        app.invokeMethod("update", work.request, object : MethodChannel.Result {
            override fun success(result: Any?) = finish()
            override fun error(code: String, message: String?, details: Any?) = finish()
            override fun notImplemented() = finish()
        })
    }

    private fun startEngine(context: Context) {
        val loader = FlutterInjector.instance().flutterLoader()
        loader.startInitialization(context)
        loader.ensureInitializationComplete(context, null)
        val engine = FlutterEngine(context)
        this.engine = engine
        val messenger = engine.dartExecutor.binaryMessenger
        sms = SmsChannels(context, messenger)
        notifications = NotificationChannels(context, messenger)
        engine.dartExecutor.executeDartEntrypoint(
            DartEntrypoint(loader.findAppBundlePath(), "backgroundMain")
        )
    }

    fun finish() {
        val work = current ?: return
        current = null
        main.removeCallbacks(giveUp)
        sms?.close()
        sms = null
        notifications?.close()
        notifications = null
        engine?.destroy()
        engine = null
        work.onDone()
    }
}

/** Connects lib/notifications/spending_notifications.dart to [SpendingNotifications]. */
internal class NotificationChannels(
    private val context: Context,
    messenger: BinaryMessenger,
) : MethodChannel.MethodCallHandler {
    private val notifications = SpendingNotifications(context)
    private val channel = MethodChannel(messenger, "expense_tracker/notifications")
    private val drawing = Executors.newSingleThreadExecutor()

    init {
        channel.setMethodCallHandler(this)
    }

    fun close() {
        channel.setMethodCallHandler(null)
        if (SpendingUpdate.app === channel) SpendingUpdate.app = null
        drawing.shutdown()
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "settings" -> result.success(notifications.settings())
            "save" -> {
                notifications.save(call.arguments()!!)
                result.success(null)
            }
            "showToday" -> {
                notifications.showToday(call.arguments())
                result.success(null)
            }
            "showReport" -> {
                notifications.showReport(call.arguments()!!)
                result.success(null)
            }
            "showWidget" -> {
                val content = call.arguments<Map<String, Any>>()!!
                drawing.execute {
                    try {
                        TodayWidget.show(context, content)
                    } finally {
                        Handler(Looper.getMainLooper()).post { result.success(null) }
                    }
                }
            }
            "addWidget" -> {
                TodayWidget.add(context)
                result.success(null)
            }
            "listen" -> {
                if (call.arguments<Boolean>() == true) {
                    SpendingUpdate.app = channel
                } else if (SpendingUpdate.app === channel) {
                    SpendingUpdate.app = null
                }
                result.success(null)
            }
            "takeWork" -> result.success(SpendingUpdate.request)
            "finishWork" -> {
                result.success(null)
                // Not while the engine is still handling this call.
                Handler(Looper.getMainLooper()).post(SpendingUpdate::finish)
            }
            else -> result.notImplemented()
        }
    }
}
