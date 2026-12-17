package com.comsats.physio_assistant

import android.app.Activity
import android.content.Intent
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.speech.RecognizerIntent
import android.speech.tts.TextToSpeech
import android.speech.tts.UtteranceProgressListener
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.Locale
import java.util.concurrent.atomic.AtomicLong

class MainActivity : FlutterActivity(), TextToSpeech.OnInitListener {
    private val channelName = "com.comsats.physio_assistant/native"
    private val speechRequestCode = 9042

    private val mainHandler = Handler(Looper.getMainLooper())
    private val utteranceCounter = AtomicLong(0L)

    private var tts: TextToSpeech? = null
    private var ttsReady = false
    private var pendingSpeechResult: MethodChannel.Result? = null

    private val ttsLock = Any()
    private var pendingTtsResult: MethodChannel.Result? = null
    private var activeUtteranceId: String? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        tts = TextToSpeech(this, this)
    }

    override fun onInit(status: Int) {
        ttsReady = (status == TextToSpeech.SUCCESS)
        if (ttsReady) {
            tts?.setOnUtteranceProgressListener(object : UtteranceProgressListener() {
                override fun onStart(utteranceId: String?) {}

                override fun onDone(utteranceId: String?) {
                    resolveUtterance(utteranceId, true)
                }

                @Deprecated("Deprecated in Java")
                override fun onError(utteranceId: String?) {
                    resolveUtterance(utteranceId, false)
                }

                override fun onError(utteranceId: String?, errorCode: Int) {
                    resolveUtterance(utteranceId, false)
                }

                override fun onStop(utteranceId: String?, interrupted: Boolean) {
                    resolveUtterance(utteranceId, false)
                }
            })
        }
    }

    /**
     * Resolves ONLY the matching utterance ID so an old interrupted utterance's
     * asynchronous onStop callback can never prematurely resolve a new utterance.
     */
    private fun resolveUtterance(utteranceId: String?, completed: Boolean) {
        var callbackToInvoke: MethodChannel.Result? = null
        synchronized(ttsLock) {
            if (utteranceId != null && utteranceId == activeUtteranceId) {
                callbackToInvoke = pendingTtsResult
                pendingTtsResult = null
                activeUtteranceId = null
            }
        }
        val cb = callbackToInvoke ?: return
        mainHandler.post { cb.success(completed) }
    }

    private fun cancelActiveUtterance() {
        var callbackToInvoke: MethodChannel.Result? = null
        synchronized(ttsLock) {
            callbackToInvoke = pendingTtsResult
            pendingTtsResult = null
            activeUtteranceId = null
        }
        tts?.stop()
        val cb = callbackToInvoke ?: return
        mainHandler.post { cb.success(false) }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getAppDataDir" -> {
                        result.success(applicationContext.filesDir.absolutePath)
                    }
                    "startVoiceInput" -> {
                        val localeTag = call.argument<String>("locale") ?: "en-US"
                        val prompt = call.argument<String>("prompt")
                            ?: "Describe your pain"
                        startVoiceRecognition(localeTag, prompt, result)
                    }
                    "speak" -> {
                        val text = call.argument<String>("text") ?: ""
                        val localeTag = call.argument<String>("locale") ?: "en-US"
                        val speechRate = call.argument<Double>("rate") ?: 0.68
                        speakTextAndAwait(text, localeTag, speechRate.toFloat(), result)
                    }
                    "stopSpeaking" -> {
                        cancelActiveUtterance()
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun startVoiceRecognition(
        localeTag: String,
        prompt: String,
        result: MethodChannel.Result
    ) {
        if (pendingSpeechResult != null) {
            result.error("BUSY", "Voice recognition is already in progress.", null)
            return
        }

        val intent = Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH).apply {
            putExtra(
                RecognizerIntent.EXTRA_LANGUAGE_MODEL,
                RecognizerIntent.LANGUAGE_MODEL_FREE_FORM
            )
            putExtra(RecognizerIntent.EXTRA_LANGUAGE, localeTag)
            putExtra(RecognizerIntent.EXTRA_LANGUAGE_PREFERENCE, localeTag)
            putExtra(RecognizerIntent.EXTRA_ONLY_RETURN_LANGUAGE_PREFERENCE, false)
            putExtra(RecognizerIntent.EXTRA_PROMPT, prompt)
        }

        try {
            pendingSpeechResult = result
            @Suppress("DEPRECATION")
            startActivityForResult(intent, speechRequestCode)
        } catch (e: Exception) {
            pendingSpeechResult = null
            result.error(
                "UNAVAILABLE",
                "Speech recognition service is not available on this device.",
                e.localizedMessage
            )
        }
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == speechRequestCode) {
            val callback = pendingSpeechResult
            pendingSpeechResult = null
            if (callback == null) return

            if (resultCode == Activity.RESULT_OK && data != null) {
                val matches = data.getStringArrayListExtra(RecognizerIntent.EXTRA_RESULTS)
                callback.success(matches?.firstOrNull() ?: "")
            } else {
                callback.success(null)
            }
        }
    }

    private fun speakTextAndAwait(
        text: String,
        localeTag: String,
        rate: Float,
        result: MethodChannel.Result
    ) {
        val engine = tts
        if (engine == null || !ttsReady || text.isBlank()) {
            result.success(false)
            return
        }

        // Cancel any prior pending utterance cleanly before queueing the new one.
        cancelActiveUtterance()

        val locale = Locale.forLanguageTag(localeTag)
        val availability = engine.setLanguage(locale)
        if (availability == TextToSpeech.LANG_MISSING_DATA ||
            availability == TextToSpeech.LANG_NOT_SUPPORTED
        ) {
            engine.setLanguage(Locale.US)
        }

        val clampedRate = rate.coerceIn(0.42f, 1.15f)
        engine.setSpeechRate(clampedRate)

        val utteranceId = "physio_utt_${utteranceCounter.incrementAndGet()}"
        synchronized(ttsLock) {
            activeUtteranceId = utteranceId
            pendingTtsResult = result
        }

        val status = engine.speak(text, TextToSpeech.QUEUE_FLUSH, null, utteranceId)
        if (status != TextToSpeech.SUCCESS) {
            resolveUtterance(utteranceId, false)
        }
    }

    override fun onDestroy() {
        cancelActiveUtterance()
        tts?.shutdown()
        tts = null
        super.onDestroy()
    }
}
