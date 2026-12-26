package com.neuro.assistant

import android.Manifest
import android.os.Build
import androidx.core.app.ActivityCompat
import com.neuro.assistant.phone.AppLauncher
import com.neuro.assistant.phone.PhoneController
import com.neuro.assistant.voice.SpeechOutputService
import com.neuro.assistant.voice.SpeechRecognitionService
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "com.neuro.assistant/native"
    private lateinit var speechIn: SpeechRecognitionService
    private lateinit var speechOut: SpeechOutputService
    private lateinit var phoneController: PhoneController
    private lateinit var appLauncher: AppLauncher

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        speechIn = SpeechRecognitionService(this)
        speechOut = SpeechOutputService(this)
        phoneController = PhoneController(this)
        appLauncher = AppLauncher(this)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "ping" -> result.success("NEURO Kotlin bridge active")
                    "requestPermissions" -> {
                        val perms = mutableListOf(
                            Manifest.permission.RECORD_AUDIO,
                            Manifest.permission.READ_CONTACTS,
                            Manifest.permission.CAMERA
                        )
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                            perms.add(Manifest.permission.POST_NOTIFICATIONS)
                        }
                        ActivityCompat.requestPermissions(this, perms.toTypedArray(), 1001)
                        result.success(true)
                    }
                    "startListening" -> {
                        val lang = call.argument<String>("language") ?: "en-IN"
                        speechIn.startListening(
                            languageTag = lang,
                            onResult = { transcript -> result.success(transcript) },
                            onError = { err -> result.error("STT_ERROR", err, null) }
                        )
                    }
                    "stopListening" -> {
                        speechIn.stopListening()
                        result.success(true)
                    }
                    "speak" -> {
                        val text = call.argument<String>("text").orEmpty()
                        val lang = call.argument<String>("language") ?: "en-IN"
                        result.success(speechOut.speak(text, lang))
                    }
                    "stopSpeaking" -> {
                        speechOut.stop()
                        result.success(true)
                    }
                    "toggle_flashlight" -> {
                        val enabled = call.argument<Boolean>("enabled") ?: false
                        val (ok, msg) = phoneController.setFlashlight(enabled)
                        result.success(mapOf("success" to ok, "message" to msg))
                    }
                    "get_battery_status" -> result.success(phoneController.getBatteryStatus())
                    "adjust_volume" -> {
                        val dir = call.argument<String>("direction") ?: "up"
                        val (ok, msg) = phoneController.adjustVolume(dir)
                        result.success(mapOf("success" to ok, "message" to msg))
                    }
                    "open_settings" -> {
                        val target = call.argument<String>("target") ?: "general"
                        val (ok, msg) = phoneController.openSettings(target)
                        result.success(mapOf("success" to ok, "message" to msg))
                    }
                    "open_application" -> {
                        val appName = call.argument<String>("application_name").orEmpty()
                        val (ok, msg) = appLauncher.launchApp(appName)
                        result.success(mapOf("success" to ok, "message" to msg))
                    }
                    else -> result.notImplemented()
                }
            }
    }

    override fun onDestroy() {
        speechIn.destroy()
        speechOut.shutdown()
        super.onDestroy()
    }
}
