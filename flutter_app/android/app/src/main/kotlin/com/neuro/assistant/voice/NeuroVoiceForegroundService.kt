package com.neuro.assistant.voice

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.Service
import android.content.Intent
import android.os.Build
import android.os.IBinder

class NeuroVoiceForegroundService : Service() {
    companion object {
        const val CHANNEL_ID = "neuro_voice_channel"
        const val NOTIFICATION_ID = 4001
    }

    private lateinit var wakeWordManager: WakeWordManager
    private val sessionManager = VoiceSessionManager()

    override fun onCreate() {
        super.onCreate()
        wakeWordManager = WakeWordManager(this)
        createNotificationChannel()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val notification = buildNotification("NEURO Voice Assistant active — say 'Hey Neuro'")
        startForeground(NOTIFICATION_ID, notification)
        wakeWordManager.start {
            if (!sessionManager.isDuplicateWakeWord()) {
                sessionManager.transitionTo(VoiceSessionState.WAKE_WORD_DETECTED)
            }
        }
        return START_STICKY
    }

    override fun onDestroy() {
        wakeWordManager.stop()
        super.onDestroy()
    }

    override fun onBind(intent: Intent?): IBinder? = null

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                CHANNEL_ID,
                "NEURO Voice Service",
                NotificationManager.IMPORTANCE_LOW
            )
            val manager = getSystemService(NotificationManager::class.java)
            manager.createNotificationChannel(channel)
        }
    }

    private fun buildNotification(text: String): Notification {
        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(this, CHANNEL_ID)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(this)
        }
        return builder
            .setContentTitle("NEURO")
            .setContentText(text)
            .setSmallIcon(android.R.drawable.ic_btn_speak_now)
            .setOngoing(true)
            .build()
    }
}
