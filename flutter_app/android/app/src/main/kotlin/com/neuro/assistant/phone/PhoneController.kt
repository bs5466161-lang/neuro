package com.neuro.assistant.phone

import android.content.Context
import android.content.Intent
import android.hardware.camera2.CameraCharacteristics
import android.hardware.camera2.CameraManager
import android.media.AudioManager
import android.os.BatteryManager
import android.provider.Settings

class PhoneController(private val context: Context) {

    fun setFlashlight(enabled: Boolean): Pair<Boolean, String> {
        return try {
            val cameraManager = context.getSystemService(Context.CAMERA_SERVICE) as CameraManager
            val cameraId = cameraManager.cameraIdList.firstOrNull { id ->
                val chars = cameraManager.getCameraCharacteristics(id)
                chars.get(CameraCharacteristics.FLASH_INFO_AVAILABLE) == true
            } ?: return Pair(false, "No camera flash available on this device.")

            cameraManager.setTorchMode(cameraId, enabled)
            Pair(true, if (enabled) "Flashlight turned on." else "Flashlight turned off.")
        } catch (e: Exception) {
            Pair(false, "Flashlight error: ${e.message}")
        }
    }

    fun getBatteryStatus(): Map<String, Any> {
        val bm = context.getSystemService(Context.BATTERY_SERVICE) as BatteryManager
        val level = bm.getIntProperty(BatteryManager.BATTERY_PROPERTY_CAPACITY)
        val isCharging = bm.isCharging
        return mapOf(
            "percentage" to level,
            "isCharging" to isCharging
        )
    }

    fun adjustVolume(direction: String): Pair<Boolean, String> {
        val audioManager = context.getSystemService(Context.AUDIO_SERVICE) as AudioManager
        val flag = when (direction.lowercase()) {
            "up", "increase" -> AudioManager.ADJUST_RAISE
            "down", "decrease" -> AudioManager.ADJUST_LOWER
            "mute" -> AudioManager.ADJUST_MUTE
            else -> return Pair(false, "Unsupported volume direction: $direction")
        }
        audioManager.adjustStreamVolume(AudioManager.STREAM_MUSIC, flag, AudioManager.FLAG_SHOW_UI)
        return Pair(true, "Volume adjusted ($direction).")
    }

    fun openSettings(target: String): Pair<Boolean, String> {
        val action = when (target.lowercase()) {
            "bluetooth" -> Settings.ACTION_BLUETOOTH_SETTINGS
            "wifi", "wi-fi" -> Settings.ACTION_WIFI_SETTINGS
            "display", "brightness" -> Settings.ACTION_DISPLAY_SETTINGS
            "location" -> Settings.ACTION_LOCATION_SOURCE_SETTINGS
            else -> Settings.ACTION_SETTINGS
        }
        val intent = Intent(action).apply { addFlags(Intent.FLAG_ACTIVITY_NEW_TASK) }
        context.startActivity(intent)
        return Pair(true, "Opened $target settings.")
    }
}
