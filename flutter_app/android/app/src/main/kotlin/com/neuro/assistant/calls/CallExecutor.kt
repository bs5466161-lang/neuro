package com.neuro.assistant.calls

import android.Manifest
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import androidx.core.content.ContextCompat

class CallExecutor(private val context: Context) {

    fun executeCall(phoneNumber: String, isTrustedContact: Boolean = false): Pair<Boolean, String> {
        val sanitized = phoneNumber.replace(Regex("[^0-9+*#]"), "")
        if (sanitized.isEmpty()) {
            return Pair(false, "Invalid phone number.")
        }

        val hasCallPermission = ContextCompat.checkSelfPermission(
            context,
            Manifest.permission.CALL_PHONE
        ) == PackageManager.PERMISSION_GRANTED

        val action = if (isTrustedContact && hasCallPermission) {
            Intent.ACTION_CALL
        } else {
            Intent.ACTION_DIAL
        }

        return try {
            val intent = Intent(action).apply {
                data = Uri.parse("tel:$sanitized")
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            }
            context.startActivity(intent)
            Pair(true, if (action == Intent.ACTION_CALL) "Calling $sanitized." else "Opened dialer for $sanitized.")
        } catch (e: Exception) {
            Pair(false, "Call failed: ${e.message}")
        }
    }
}
