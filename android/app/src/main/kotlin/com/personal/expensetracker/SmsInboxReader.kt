package com.personal.expensetracker

import android.content.ContentResolver
import android.provider.Telephony.Sms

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
        arrayOf(Sms._ID, Sms.ADDRESS, Sms.BODY, Sms.DATE),
        "${Sms.DATE} >= ?",
        arrayOf(sinceMs.toString()),
        "${Sms.DATE} DESC, ${Sms._ID} DESC"
    )?.use { cursor ->
        val id = cursor.getColumnIndexOrThrow(Sms._ID)
        val address = cursor.getColumnIndexOrThrow(Sms.ADDRESS)
        val body = cursor.getColumnIndexOrThrow(Sms.BODY)
        val date = cursor.getColumnIndexOrThrow(Sms.DATE)

        var hasRow = cursor.moveToPosition(offset)
        while (hasRow && messages.size < limit) {
            messages.add(
                mapOf(
                    "id" to cursor.getLong(id).toString(),
                    "sender" to (cursor.getString(address) ?: ""),
                    "body" to (cursor.getString(body) ?: ""),
                    "timestampMs" to cursor.getLong(date)
                )
            )
            hasRow = cursor.moveToNext()
        }
    }
    return messages
}
