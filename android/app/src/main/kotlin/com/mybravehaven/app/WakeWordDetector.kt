package com.mybravehaven.app

import android.content.Context
import android.media.AudioFormat
import android.media.AudioRecord
import android.media.MediaRecorder
import android.os.Build
import android.util.Log
import org.json.JSONObject
import org.vosk.Model
import org.vosk.Recognizer
import java.io.File
import java.util.Locale
import kotlin.concurrent.thread

class WakeWordDetector(
    private val context: Context,
    private val filesDir: File,
    private val evidenceRecorder: EvidenceRecorder? = null
) {
    companion object {
        private const val TAG = "WakeWordDetector"
        private const val SAMPLE_RATE = 16000
        private const val TRIGGER_COOLDOWN_MS = 5_000L
        private const val MODEL_DIR = "vosk-model-small-en-us-0.15"

        // 🆕 Confidence thresholds
        private const val MIN_CONFIDENCE_SOS = 100.0      // Stricter for SOS (safety)
        private const val MIN_CONFIDENCE_EVIDENCE = 80.0  // More lenient for evidence
    }

    data class Phrase(
        val original: String,
        val normalized: String,
        val category: String,
        val tokenCount: Int
    )

    private var audioRecord: AudioRecord? = null
    private var voskModel: Model? = null
    private var recognizer: Recognizer? = null
    private var phrases: List<Phrase> = emptyList()
    private var isListening = false
    private var recordingThread: Thread? = null

    private var lastTriggerAtMs = 0L
    private var lastTriggerKey: String? = null

    private var onWakeWordDetected: ((String, String) -> Unit)? = null
    private var onModelReady: (() -> Unit)? = null

    // Fuzzy double-confirm memory (for evidence only)
    private var lastFuzzyAtMs = 0L
    private var lastFuzzyKey: String? = null

    // 🆕 Store last JSON for confidence checking
    private var lastRecognizerJson: String = "{}"

    private val minBufferBytes by lazy {
        val min = AudioRecord.getMinBufferSize(
            SAMPLE_RATE,
            AudioFormat.CHANNEL_IN_MONO,
            AudioFormat.ENCODING_PCM_16BIT
        )
        (min.coerceAtLeast(4096)) * 4
    }

    fun setOnWakeWordDetectedListener(listener: (wakeWord: String, category: String) -> Unit) {
        onWakeWordDetected = listener
        Log.d(TAG, "✅ Wake word listener set")
    }

    fun setOnModelReadyListener(listener: () -> Unit) {
        onModelReady = listener
    }

    fun setPhrases(wakeWords: List<BraveHavenDbHelper.WakeWordRow>) {
        phrases = wakeWords
            .mapNotNull { row ->
                val text = row.text.trim()
                val cat = (row.category.ifBlank { "sos" }).trim()
                if (text.isEmpty()) null else {
                    val norm = normalize(text)
                    val tokens = norm.split(Regex("\\s+")).filter { it.isNotEmpty() }
                    Phrase(text, norm, cat, tokens.size)
                }
            }
            .distinctBy { it.normalized }
            .sortedByDescending { it.tokenCount }

        Log.d(
            TAG,
            "Loaded ${phrases.size} phrases: ${phrases.joinToString { "${it.original}(${it.category})" }}"
        )
    }

    fun initModel() {
        thread {
            try {
                val target = File(filesDir, MODEL_DIR)
                if (!target.exists() || target.list()?.isEmpty() == true) {
                    Log.d(TAG, "Unpacking Vosk model from assets → ${target.absolutePath}")
                    AssetCopier.copyAssetsRecursively(context.assets, MODEL_DIR, target)
                }
                voskModel = Model(target.absolutePath)
                Log.d(TAG, "✅ Vosk model loaded: ${target.absolutePath}")

                android.os.Handler(android.os.Looper.getMainLooper()).post {
                    onModelReady?.invoke()
                }
            } catch (e: Exception) {
                Log.e(TAG, "❌ Vosk init error", e)
            }
        }
    }

    fun startListening() {
        if (isListening || voskModel == null) {
            Log.w(
                TAG,
                "Cannot start listening: isListening=$isListening, modelLoaded=${voskModel != null}"
            )
            return
        }

        isListening = true
        lastTriggerAtMs = 0L
        lastTriggerKey = null
        lastFuzzyAtMs = 0L
        lastFuzzyKey = null

        try {
            recognizer = Recognizer(voskModel, SAMPLE_RATE.toFloat()).apply {
                try {
                    setMaxAlternatives(5)
                    setWords(true)
                } catch (_: Exception) {
                }
            }

            val source =
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N && supportsUnprocessed()) {
                    MediaRecorder.AudioSource.UNPROCESSED
                } else {
                    MediaRecorder.AudioSource.VOICE_RECOGNITION
                }

            audioRecord = createAudioRecord(source)

            if (audioRecord?.state != AudioRecord.STATE_INITIALIZED) {
                Log.e(TAG, "❌ AudioRecord initialization failed")
                isListening = false
                return
            }

            disableAudioProcessingIfPresent(source)

            audioRecord?.startRecording()

            if (audioRecord?.recordingState != AudioRecord.RECORDSTATE_RECORDING) {
                Log.e(TAG, "❌ AudioRecord not in recording state!")
                isListening = false
                return
            }

            Log.d(TAG, "🎧 Listening started. Phrases: ${phrases.map { it.original }}")

            recordingThread = thread {
                android.os.Process.setThreadPriority(android.os.Process.THREAD_PRIORITY_URGENT_AUDIO)
                processAudioStream()
            }
        } catch (e: Exception) {
            Log.e(TAG, "Start listening error", e)
            isListening = false
        }
    }

    private fun createAudioRecord(source: Int): AudioRecord {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            AudioRecord.Builder()
                .setAudioSource(source)
                .setAudioFormat(
                    AudioFormat.Builder()
                        .setEncoding(AudioFormat.ENCODING_PCM_16BIT)
                        .setSampleRate(SAMPLE_RATE)
                        .setChannelMask(AudioFormat.CHANNEL_IN_MONO)
                        .build()
                )
                .setBufferSizeInBytes(minBufferBytes)
                .build()
        } else {
            @Suppress("DEPRECATION")
            AudioRecord(
                source,
                SAMPLE_RATE,
                AudioFormat.CHANNEL_IN_MONO,
                AudioFormat.ENCODING_PCM_16BIT,
                minBufferBytes
            )
        }
    }

    private fun disableAudioProcessingIfPresent(source: Int) {
        if (source == MediaRecorder.AudioSource.UNPROCESSED) return
        try {
            val id = audioRecord?.audioSessionId ?: return
            runCatching {
                if (android.media.audiofx.NoiseSuppressor.isAvailable()) {
                    android.media.audiofx.NoiseSuppressor.create(id)
                        ?.apply { enabled = false; Log.d(TAG, "✓ Disabled NoiseSuppressor") }
                }
            }
            runCatching {
                if (android.media.audiofx.AutomaticGainControl.isAvailable()) {
                    android.media.audiofx.AutomaticGainControl.create(id)
                        ?.apply { enabled = false; Log.d(TAG, "✓ Disabled AGC") }
                }
            }
            runCatching {
                if (android.media.audiofx.AcousticEchoCanceler.isAvailable()) {
                    android.media.audiofx.AcousticEchoCanceler.create(id)
                        ?.apply { enabled = false; Log.d(TAG, "✓ Disabled AEC") }
                }
            }
        } catch (e: Exception) {
            Log.e(TAG, "Audio processing disable error", e)
        }
    }

    private fun processAudioStream() {
        val shorts = ShortArray(minBufferBytes / 2)
        val bytes = ByteArray(minBufferBytes)

        try {
            while (isListening) {
                val read = readAudioData(shorts)

                if (read <= 0) {
                    Log.w(TAG, "⚠️ AudioRecord read returned: $read")
                    Thread.sleep(100)
                    continue
                }

                // Convert to little-endian
                var j = 0
                for (i in 0 until read) {
                    val v = shorts[i].toInt()
                    bytes[j++] = (v and 0xFF).toByte()
                    bytes[j++] = ((v ushr 8) and 0xFF).toByte()
                }

                evidenceRecorder?.appendPcmData(bytes, read * 2)

                val complete = recognizer?.acceptWaveForm(bytes, read * 2) ?: false
                if (complete) {
                    val resultJson = recognizer?.result ?: "{}"
                    lastRecognizerJson = resultJson // 🆕 Store for confidence checking
                    Log.d(TAG, "🎤 Vosk FINAL: $resultJson")
                    val (top, alts) = extractFinalTexts(resultJson)
                    val finalText = top
                    Log.d(TAG, "🔍 FINAL top='$finalText' alts=$alts")

                    if (finalText.isNotEmpty() || alts.isNotEmpty()) {
                        evaluateTexts(finalText, alts, isFinal = true)
                    } else {
                        Log.w(TAG, "⚠️ FINAL text was empty!")
                    }
                } else {
                    val partialJson = recognizer?.partialResult ?: "{}"
                    if (partialJson.contains("\"partial\"") && !partialJson.contains("\"partial\":\"\"")) {
                        Log.d(TAG, "🎤 Vosk PARTIAL: $partialJson")
                    }
                    val partialText = extractPartialText(partialJson)
                    if (partialText.isNotEmpty()) {
                        evaluateTexts(partialText, emptyList(), isFinal = false)
                    }
                }
            }
        } catch (e: Exception) {
            Log.e(TAG, "Listening loop error", e)
        }
    }

    private fun readAudioData(buffer: ShortArray): Int {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            audioRecord?.read(buffer, 0, buffer.size, AudioRecord.READ_BLOCKING) ?: 0
        } else {
            audioRecord?.read(buffer, 0, buffer.size) ?: 0
        }
    }

    fun stopListening() {
        isListening = false
        runCatching { audioRecord?.stop() }
        runCatching { audioRecord?.release() }
        audioRecord = null
        recognizer = null
        runCatching { recordingThread?.interrupt() }
        recordingThread = null
        Log.d(TAG, "🛑 Listening stopped")
    }

    // ===================== Matching logic =====================

    private fun evaluateTexts(primaryText: String, altTexts: List<String>, isFinal: Boolean) {
        if (phrases.isEmpty()) {
            Log.w(TAG, "⚠️ No phrases loaded to evaluate against")
            return
        }

        val candidates = buildList {
            if (primaryText.isNotEmpty()) add(primaryText)
            altTexts.forEach { if (it.isNotEmpty()) add(it) }
        }
            .map { normalize(it) }
            .distinct()

        if (candidates.isEmpty()) return

        // 1) Exact word-boundary match with confidence check
        val exactHit = findExactHit(candidates, isFinal)
        if (exactHit != null) {
            triggerIfNotCoolingDown(exactHit)
            return
        }

        // 2) Fuzzy (finals only, evidence only, 2x confirm)
        if (isFinal) {
            val fuzzyHit = findFuzzyHit(candidates)
            if (fuzzyHit != null) {
                triggerIfNotCoolingDown(fuzzyHit, fuzzy = true)
                return
            }
        }

        Log.d(TAG, "❌ No match found for: $candidates")
    }

    // 🆕 Updated with confidence checking
    private fun findExactHit(candidates: List<String>, isFinal: Boolean): Phrase? {
        for (cand in candidates) {
            for (p in phrases) {
                val allow = if (p.tokenCount <= 1) isFinal else true
                if (!allow) continue

                if (wordBoundaryMatch(cand, p)) {
                    // 🆕 Check confidence before accepting
                    val confidence = getConfidenceForText(cand, lastRecognizerJson)
                    val minConf = if (p.category.equals("sos", ignoreCase = true)) {
                        MIN_CONFIDENCE_SOS
                    } else {
                        MIN_CONFIDENCE_EVIDENCE
                    }

                    if (confidence >= minConf) {
                        Log.d(TAG, "✅ EXACT MATCH: '${p.original}' in '$cand' (conf: $confidence)")
                        return p
                    } else {
                        Log.d(
                            TAG,
                            "⚠️ Low confidence rejected: '${p.original}' (conf: $confidence < $minConf)"
                        )
                    }
                }
            }
        }
        return null
    }

    private fun findFuzzyHit(candidates: List<String>): Phrase? {
        var bestPhrase: Phrase? = null
        var bestDist = Int.MAX_VALUE
        var bestKey: String? = null

        for (cand in candidates) {
            for (p in phrases) {
                val isEvidence = p.category.equals("evidence", ignoreCase = true)
                if (!isEvidence) continue

                val d = minDistanceToPhrase(cand, p)
                if (d < bestDist) {
                    bestDist = d
                    bestPhrase = p
                    bestKey = cand
                }
            }
        }

        if (bestPhrase != null) {
            val th = fuzzyThresholdFor(bestPhrase)
            val key = bestPhrase.normalized

            if (bestDist <= th) {
                val now = System.currentTimeMillis()
                return if (lastFuzzyKey == key && (now - lastFuzzyAtMs) < 2000) {
                    Log.d(TAG, "🎯 FUZZY CONFIRMED '${bestPhrase.original}' d=$bestDist ≤ $th")
                    lastFuzzyKey = null
                    lastFuzzyAtMs = 0L
                    bestPhrase
                } else {
                    lastFuzzyKey = key
                    lastFuzzyAtMs = now
                    Log.d(
                        TAG,
                        "🤏 FUZZY CANDIDATE '${bestPhrase.original}' d=$bestDist ≤ $th (await confirm)"
                    )
                    null
                }
            } else {
                Log.d(
                    TAG,
                    "🧪 Fuzzy rejected: best='${bestPhrase.original}' d=$bestDist th=$th cand='$bestKey'"
                )
            }
        }
        return null
    }

    private fun triggerIfNotCoolingDown(hit: Phrase, fuzzy: Boolean = false) {
        val now = System.currentTimeMillis()
        if (now - lastTriggerAtMs < TRIGGER_COOLDOWN_MS && lastTriggerKey == hit.normalized) {
            Log.d(TAG, "⏸️ Cooldown active for '${hit.original}' - skipping")
            return
        }
        lastTriggerAtMs = now
        lastTriggerKey = hit.normalized

        Log.d(
            TAG,
            "🎯 Wake word TRIGGERED: '${hit.original}' (category: ${hit.category})" + if (fuzzy) " [fuzzy]" else ""
        )
        try {
            onWakeWordDetected?.invoke(hit.original, hit.category)
            Log.d(TAG, "✅ Callback invoked successfully")
        } catch (e: Exception) {
            Log.e(TAG, "❌ Error invoking callback", e)
        }
    }

    // ===================== Confidence checking =====================

    // 🆕 Extract confidence for a specific text from Vosk JSON
    private fun getConfidenceForText(text: String, json: String): Double {
        return try {
            val obj = JSONObject(json)
            val alternatives = obj.optJSONArray("alternatives") ?: return 0.0

            val normText = normalize(text)
            for (i in 0 until alternatives.length()) {
                val alt = alternatives.getJSONObject(i)
                val altText = alt.optString("text", "")
                if (normalize(altText) == normText) {
                    return alt.optDouble("confidence", 0.0)
                }
            }
            0.0 // Not found in alternatives
        } catch (e: Exception) {
            Log.e(TAG, "Error extracting confidence", e)
            0.0
        }
    }

    // ===================== Text utils =====================

    private fun wordBoundaryMatch(normText: String, phrase: Phrase): Boolean {
        val pat = Regex("\\b${Regex.escape(phrase.normalized)}\\b", setOf(RegexOption.IGNORE_CASE))
        return pat.containsMatchIn(normText)
    }

    private fun minDistanceToPhrase(normText: String, phrase: Phrase): Int {
        val words = normText.split(Regex("\\s+")).filter { it.isNotEmpty() }
        val target = phrase.normalized
        if (words.isEmpty()) return Int.MAX_VALUE

        if (phrase.tokenCount <= 1) {
            return words.minOfOrNull { w -> levenshtein(w, target) } ?: Int.MAX_VALUE
        }

        if (words.size < phrase.tokenCount) return Int.MAX_VALUE
        var best = Int.MAX_VALUE
        for (i in 0..words.size - phrase.tokenCount) {
            val window = words.subList(i, i + phrase.tokenCount).joinToString(" ")
            val d = levenshtein(window, target)
            if (d < best) best = d
        }
        return best
    }

    // 🆕 Slightly relaxed thresholds for "evidence"
    private fun fuzzyThresholdFor(p: Phrase): Int {
        val n = p.normalized.length
        val base = when {
            n <= 4 -> 1
            n <= 7 -> 2
            n <= 10 -> 3  // "evidence" = 8 chars → threshold 3
            else -> 4
        }
        return base + (p.tokenCount - 1)
    }

    private fun levenshtein(a: String, b: String): Int {
        if (a == b) return 0
        if (a.isEmpty()) return b.length
        if (b.isEmpty()) return a.length
        val prev = IntArray(b.length + 1) { it }
        val curr = IntArray(b.length + 1)
        for (i in a.indices) {
            curr[0] = i + 1
            for (j in b.indices) {
                val cost = if (a[i] == b[j]) 0 else 1
                curr[j + 1] = minOf(
                    curr[j] + 1,
                    prev[j + 1] + 1,
                    prev[j] + cost
                )
            }
            for (k in prev.indices) prev[k] = curr[k]
        }
        return prev[b.length]
    }

    private data class FinalTexts(val top: String, val alts: List<String>)

    private fun extractFinalTexts(json: String): FinalTexts {
        return try {
            val obj = JSONObject(json)

            var top = obj.optString("text", "").trim()
            val alts = mutableListOf<String>()

            val alternatives = obj.optJSONArray("alternatives")
            if (alternatives != null && alternatives.length() > 0) {
                for (i in 0 until alternatives.length()) {
                    val t = alternatives.getJSONObject(i).optString("text", "").trim()
                    if (t.isNotEmpty()) alts.add(t)
                }
                if (top.isEmpty() && alts.isNotEmpty()) top = alts.first()
            }

            if (top.isEmpty() && alts.isEmpty()) {
                val words = obj.optJSONArray("result")
                if (words != null && words.length() > 0) {
                    val sb = StringBuilder()
                    for (i in 0 until words.length()) {
                        val w = words.getJSONObject(i).optString("word", "").trim()
                        if (w.isNotEmpty()) sb.append(w).append(' ')
                    }
                    val joined = sb.toString().trim()
                    top = joined
                }
            }

            Log.d(TAG, "📝 extractFinalTexts: top='$top' alts=$alts")
            FinalTexts(top, alts)
        } catch (e: Exception) {
            Log.e(TAG, "❌ Error extracting final texts", e)
            FinalTexts("", emptyList())
        }
    }

    private fun extractPartialText(json: String): String {
        return try {
            JSONObject(json).optString("partial", "").trim()
        } catch (_: Exception) {
            ""
        }
    }

    private fun normalize(s: String): String {
        return s.lowercase(Locale.getDefault())
            .replace(Regex("[^\\p{L}\\p{Nd}]+"), " ")
            .trim()
            .replace(Regex("\\s+"), " ")
    }

    private fun supportsUnprocessed(): Boolean {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            val am = context.getSystemService(Context.AUDIO_SERVICE) as android.media.AudioManager
            am.getProperty(android.media.AudioManager.PROPERTY_SUPPORT_AUDIO_SOURCE_UNPROCESSED) == "true"
        } else false
    }
}