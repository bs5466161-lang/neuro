package com.neuro.assistant.notifications

import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification

class NeuroNotificationListener : NotificationListenerService() {

    companion object {
        private val recentNotifications = mutableListOf<Map<String, Any>>()

        fun getRecent(limit: Int = 5): List<Map<String, Any>> {
            return recentNotifications.take(limit)
        }
    }

    override fun onNotificationPosted(sbn: StatusBarNotification?) {
        sbn ?: return
        val extras = sbn.notification.extras
        val title = extras.getString("android.title") ?: ""
        val text = extras.getCharSequence("android.text")?.toString() ?: ""
        if (title.isEmpty() && text.isEmpty()) return

        recentNotifications.add(
            0,
            mapOf(
                "package" to sbn.packageName,
                "title" to title,
                "text" to text,
                "timestamp" to sbn.postTime
            )
        )
        if (recentNotifications.size > 30) {
            recentNotifications.removeAt(recentNotifications.lastIndex)
        }
    }
}
