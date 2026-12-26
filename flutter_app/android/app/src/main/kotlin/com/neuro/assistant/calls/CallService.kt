package com.neuro.assistant.calls

import android.content.Context
import android.content.Intent
import android.net.Uri

class CallService(private val context: Context) {

    fun openDialer(phoneNumber: String): Pair<Boolean, String> {
        val sanitized = phoneNumber.replace(Regex("[^0-9+*#]"), "")
        if (sanitized.isEmpty()) {
            return Pair(false, "Invalid phone number.")
        }
        return try {
            val intent = Intent(Intent.ACTION_DIAL).apply {
                data = Uri.parse("tel:$sanitized")
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            }
            context.startActivity(intent)
            Pair(true, "Opened dialer.")
        } catch (e: Exception) {
            Pair(false, "Failed to open dialer: ${e.message}")
        }
    }
}
