package com.neuro.assistant.alarms

import android.content.Context
import android.content.Intent
import android.provider.AlarmClock

class AlarmService(private val context: Context) {

    fun createAlarm(hour: Int, minute: Int, label: String = "NEURO Alarm"): Pair<Boolean, String> {
        return try {
            val intent = Intent(AlarmClock.ACTION_SET_ALARM).apply {
                putExtra(AlarmClock.EXTRA_HOUR, hour)
                putExtra(AlarmClock.EXTRA_MINUTES, minute)
                putExtra(AlarmClock.EXTRA_MESSAGE, label)
                putExtra(AlarmClock.EXTRA_SKIP_UI, false)
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            }
            context.startActivity(intent)
            Pair(true, "Alarm intent launched for %02d:%02d.".format(hour, minute))
        } catch (e: Exception) {
            Pair(false, "Failed to create alarm: ${e.message}")
        }
    }
}
