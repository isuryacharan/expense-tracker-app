package com.personal.expensetracker

import android.content.Context
import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors

/** Connects lib/sms/sms_reader.dart to the inbox and to incoming messages. */
internal class SmsChannels(
    private val context: Context,
    messenger: BinaryMessenger,
) : MethodChannel.MethodCallHandler, EventChannel.StreamHandler {
    private val methods = MethodChannel(messenger, "expense_tracker/sms")
    private val events = EventChannel(messenger, "expense_tracker/sms_received")
    private val background = Executors.newSingleThreadExecutor()
    private val main = Handler(Looper.getMainLooper())
    private var receiver: SmsReceiver? = null

    init {
        methods.setMethodCallHandler(this)
        events.setStreamHandler(this)
    }

    fun close() {
        methods.setMethodCallHandler(null)
        events.setStreamHandler(null)
        stopReceiver()
        background.shutdown()
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "getMessages" -> getMessages(call, result)
            "getMessage" -> getMessage(call, result)
            else -> result.notImplemented()
        }
    }

    private fun getMessages(call: MethodCall, result: MethodChannel.Result) {
        val sinceMs = call.argument<Number>("sinceMs")!!.toLong()
        val limit = call.argument<Int>("limit")!!
        val offset = call.argument<Int>("offset")!!
        if (limit !in 1..1000 || offset < 0) {
            result.error("INVALID_ARGUMENT", "limit must be 1 to 1000 and offset at least 0", null)
            return
        }
        inBackground(result) { readInbox(context.contentResolver, sinceMs, limit, offset) }
    }

    private fun getMessage(call: MethodCall, result: MethodChannel.Result) {
        val id = call.argument<String>("id")!!
        inBackground(result) { readMessage(context.contentResolver, id) }
    }

    private fun inBackground(result: MethodChannel.Result, read: () -> Any?) {
        background.execute {
            // Errors carry no details, so message content cannot end up in one.
            val reply: () -> Unit = try {
                val value = read()
                ({ result.success(value) })
            } catch (_: SecurityException) {
                ({ result.error("PERMISSION_DENIED", "READ_SMS is not granted", null) })
            } catch (_: Exception) {
                ({ result.error("READ_FAILED", "Could not read the SMS inbox", null) })
            }
            main.post(reply)
        }
    }

    override fun onListen(arguments: Any?, sink: EventChannel.EventSink) {
        stopReceiver()
        receiver = SmsReceiver(sink::success).also { it.register(context) }
    }

    override fun onCancel(arguments: Any?) = stopReceiver()

    private fun stopReceiver() {
        receiver?.unregister()
        receiver = null
    }
}
