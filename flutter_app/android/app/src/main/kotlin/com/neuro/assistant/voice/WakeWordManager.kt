package com.neuro.assistant.voice

import android.content.Context

class WakeWordManager(private val context: Context) {
    var isEnabled: Boolean = false
        private set

    var sensitivity: Float = 0.6f

    fun start(onWakeWordDetected: () -> Unit) {
        isEnabled = true
        // Hook for Porcupine / offline keyword spotter initialization.
        // Never streams continuous audio to cloud AI.
    }

    fun stop() {
        isEnabled = false
    }
}
