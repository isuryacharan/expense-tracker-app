package com.personal.expensetracker

import android.Manifest
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.os.Build
import android.provider.Telephony.Sms.Intents

/** Reports each incoming SMS once, with the parts of a multipart message joined. */
internal class SmsReceiver(
    private val onMessage: (Map<String, Any>) -> Unit
) : BroadcastReceiver() {
    private var registeredContext: Context? = null

    fun register(context: Context) {
        val filter = IntentFilter(Intents.SMS_RECEIVED_ACTION)
        // Only the system holds BROADCAST_SMS, so other apps cannot send us fake messages.
        val senderPermission = Manifest.permission.BROADCAST_SMS
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            context.registerReceiver(this, filter, senderPermission, null, Context.RECEIVER_EXPORTED)
        } else {
            context.registerReceiver(this, filter, senderPermission, null)
        }
        registeredContext = context
    }

    fun unregister() {
        registeredContext?.unregisterReceiver(this)
        registeredContext = null
    }

    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != Intents.SMS_RECEIVED_ACTION) return
        // One broadcast carries all the parts of one message, in order.
        val parts = Intents.getMessagesFromIntent(intent)?.filterNotNull().orEmpty()
        val first = parts.firstOrNull() ?: return
        onMessage(
            mapOf(
                "sender" to (first.displayOriginatingAddress ?: ""),
                "body" to parts.joinToString("") { it.displayMessageBody ?: "" },
                // The inbox also stores the received time, not the network's sent time.
                "timestampMs" to System.currentTimeMillis()
            )
        )
    }
}
