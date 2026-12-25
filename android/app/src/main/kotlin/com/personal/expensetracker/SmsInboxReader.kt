package com.personal.expensetracker

import android.content.ContentResolver
import android.database.Cursor
import android.provider.Telephony.Sms

private val COLUMNS = arrayOf(Sms._ID, Sms.ADDRESS, Sms.BODY, Sms.DATE)

/** Reads one page of the inbox, newest first. Blocking: call it off the main thread. */
internal fun readInbox(
    resolver: ContentResolver,
    sinceMs: Long,
    limit: Int,
    offset: Int
): List<Map<String, Any>> {
    val messages = ArrayList<Map<String, Any>>()
    // Paging uses the cursor because LIMIT is not an official part of the SMS provider's contract.
    resolver.query(
        Sms.Inbox.CONTENT_URI,
        COLUMNS,
        "${Sms.DATE} >= ?",
        arrayOf(sinceMs.toString()),
        "${Sms.DATE} DESC, ${Sms._ID} DESC"
    )?.use { cursor ->
        var hasRow = cursor.moveToPosition(offset)
        while (hasRow && messages.size < limit) {
            messages.add(cursor.toMessage())
            hasRow = cursor.moveToNext()
        }
    }
    return messages
}

/** Reads one inbox message, or returns null when it was deleted. Blocking. */
internal fun readMessage(resolver: ContentResolver, id: String): Map<String, Any>? =
    resolver.query(Sms.Inbox.CONTENT_URI, COLUMNS, "${Sms._ID} = ?", arrayOf(id), null)
        ?.use { cursor -> if (cursor.moveToFirst()) cursor.toMessage() else null }

private fun Cursor.toMessage(): Map<String, Any> = mapOf(
    "id" to getLong(getColumnIndexOrThrow(Sms._ID)).toString(),
    "sender" to (getString(getColumnIndexOrThrow(Sms.ADDRESS)) ?: ""),
    "body" to (getString(getColumnIndexOrThrow(Sms.BODY)) ?: ""),
    "timestampMs" to getLong(getColumnIndexOrThrow(Sms.DATE))
)
