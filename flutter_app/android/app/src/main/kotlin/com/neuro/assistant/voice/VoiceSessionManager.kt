package com.neuro.assistant.voice

enum class VoiceSessionState {
    IDLE,
    WAKE_WORD_DETECTED,
    LISTENING,
    PROCESSING,
    CONTACT_RESOLUTION,
    CONFIRMATION,
    EXECUTING,
    SPEAKING,
    COMPLETED,
    ERROR
}

class VoiceSessionManager {
    var state: VoiceSessionState = VoiceSessionState.IDLE
        private set

    var lastWakeTimestampMs: Long = 0L
        private set

    fun transitionTo(newState: VoiceSessionState) {
        state = newState
        if (newState == VoiceSessionState.WAKE_WORD_DETECTED) {
            lastWakeTimestampMs = System.currentTimeMillis()
        }
    }

    fun isDuplicateWakeWord(cooldownMs: Long = 2000L): Boolean {
        return (System.currentTimeMillis() - lastWakeTimestampMs) < cooldownMs
    }
}
