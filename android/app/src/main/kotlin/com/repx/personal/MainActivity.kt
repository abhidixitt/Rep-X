package com.repx.personal

import android.content.Intent
import android.net.Uri
import android.speech.tts.TextToSpeech
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.Locale

class MainActivity : FlutterActivity(), TextToSpeech.OnInitListener {
    private val channelName = "com.repx.personal/skill_academy"
    private var speech: TextToSpeech? = null
    private var speechReady = false

    override fun onCreate(savedInstanceState: android.os.Bundle?) {
        super.onCreate(savedInstanceState)
        speech = TextToSpeech(this, this)
    }

    override fun onInit(status: Int) {
        speechReady = status == TextToSpeech.SUCCESS
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "readSkillLanguage" -> result.success(
                        getSharedPreferences("rep_x_academy", MODE_PRIVATE)
                            .getString("language", "en") ?: "en"
                    )
                    "writeSkillLanguage" -> {
                        val language = call.argument<String>("language")
                        if (language !in listOf("en", "hi", "hinglish")) {
                            result.error("invalid_language", "Unsupported language", null)
                        } else {
                            getSharedPreferences("rep_x_academy", MODE_PRIVATE).edit()
                                .putString("language", language).apply()
                            result.success(true)
                        }
                    }
                    "speakGuide" -> {
                        val text = call.argument<String>("text")?.trim().orEmpty()
                        val language = call.argument<String>("language") ?: "en"
                        val rate = (call.argument<Double>("rate") ?: 1.0).coerceIn(0.7, 1.3)
                        val locale = if (language == "hi") Locale.forLanguageTag("hi-IN")
                            else Locale.forLanguageTag("en-IN")
                        val engine = speech
                        if (!speechReady || engine == null || text.isEmpty()) {
                            result.success(false)
                        } else {
                            val available = engine.isLanguageAvailable(locale)
                            if (available < TextToSpeech.LANG_AVAILABLE) {
                                result.success(false)
                            } else {
                                engine.language = locale
                                engine.setSpeechRate(rate.toFloat())
                                result.success(engine.speak(text, TextToSpeech.QUEUE_FLUSH, null, "rep-x-guide"))
                            }
                        }
                    }
                    "stopGuide" -> {
                        speech?.stop()
                        result.success(true)
                    }
                    "openResource" -> {
                        val address = call.argument<String>("url")
                        val uri = runCatching { Uri.parse(address) }.getOrNull()
                        if (uri?.scheme != "https" || uri.host.isNullOrBlank()) {
                            result.success(false)
                        } else {
                            runCatching {
                                startActivity(Intent(Intent.ACTION_VIEW, uri))
                                true
                            }.onSuccess(result::success).onFailure { result.success(false) }
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }

    override fun onDestroy() {
        speech?.stop()
        speech?.shutdown()
        speech = null
        super.onDestroy()
    }
}
