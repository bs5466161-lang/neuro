package com.neuro.assistant.phone

import android.content.Context
import android.content.Intent

class AppLauncher(private val context: Context) {

    private val aliases = mapOf(
        "whatsapp" to "com.whatsapp",
        "youtube" to "com.google.android.youtube",
        "chrome" to "com.android.chrome",
        "instagram" to "com.instagram.android",
        "maps" to "com.google.android.apps.maps",
        "google maps" to "com.google.android.apps.maps"
    )

    fun launchApp(appName: String): Pair<Boolean, String> {
        val pm = context.packageManager
        val normalized = appName.trim().lowercase()
        val aliasPkg = aliases[normalized]

        if (aliasPkg != null) {
            val intent = pm.getLaunchIntentForPackage(aliasPkg)
            if (intent != null) {
                intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                context.startActivity(intent)
                return Pair(true, "Opened $appName.")
            }
        }

        val installed = pm.getInstalledApplications(0)
        for (app in installed) {
            val label = pm.getApplicationLabel(app).toString().lowercase()
            if (label.contains(normalized)) {
                val intent = pm.getLaunchIntentForPackage(app.packageName)
                if (intent != null) {
                    intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                    context.startActivity(intent)
                    return Pair(true, "Opened ${pm.getApplicationLabel(app)}.")
                }
            }
        }

        return Pair(false, "Application '$appName' is not installed.")
    }
}
