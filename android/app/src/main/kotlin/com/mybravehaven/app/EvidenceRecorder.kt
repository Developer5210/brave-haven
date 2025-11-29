package com.mybravehaven.app

import android.content.Context
import android.util.Log
import java.io.BufferedOutputStream
import java.io.File
import java.io.FileOutputStream
import java.io.RandomAccessFile
import java.time.LocalDateTime
import java.time.format.DateTimeFormatter
import java.time.format.DateTimeFormatterBuilder
import java.time.temporal.ChronoField
import java.util.UUID
import java.util.concurrent.atomic.AtomicBoolean
import kotlin.concurrent.thread

class EvidenceRecorder(
    private val context: Context,
    private val filesDir: File,
    private val prefsName: String,
    private var profileId: String?
) {
    companion object {
        private const val TAG = "EvidenceRecorder"
        private const val SAMPLE_RATE = 16000

        private const val K_REC_ACTIVE = "rec_active"
        private const val K_REC_STARTED_AT = "rec_started_at"
        private const val K_REC_FILE = "rec_file"
        private const val K_REC_PROFILE_ID = "rec_profile_id"
        private const val K_REC_WAKE_WORD = "rec_wake_word"
        private const val K_REC_CATEGORY = "rec_category"
    }

    private val active = AtomicBoolean(false)
    private var headerRaf: RandomAccessFile? = null
    private var dataOut: BufferedOutputStream? = null
    private var startedAtMs: Long = 0L
    private var dataBytes: Long = 0L
    private var lastFlushAtBytes: Long = 0L
    private var currentPath: String? = null
    private var currentWakeWord: String? = null
    private var currentCategory: String? = null

    fun setProfileId(id: String?) {
        profileId = id
        Log.d(TAG, "Profile ID updated: $id")
    }

    fun isRecording(): Boolean = active.get()

    fun startRecording(wakeWord: String, category: String) {
        if (active.get()) {
            Log.w(TAG, "Already recording")
            return
        }

        try {
            val dir = File(filesDir, "evidence").apply {
                if (!exists()) mkdirs()
            }
            val timestamp = System.currentTimeMillis()
            val categoryPrefix = if (category.lowercase() == "sos") "sos" else "evidence"
            val file = File(dir, "${categoryPrefix}_${timestamp}.wav")

            headerRaf = RandomAccessFile(file, "rw").apply {
                setLength(44) // reserve space for WAV header
            }

            dataOut = BufferedOutputStream(
                FileOutputStream(file, true),
                64 * 1024  // large buffer for continuous recording
            )

            dataBytes = 0L
            lastFlushAtBytes = 0L
            startedAtMs = System.currentTimeMillis()
            currentPath = file.absolutePath
            currentWakeWord = wakeWord
            currentCategory = category
            active.set(true)

            saveRecordingStatus(file.absolutePath, wakeWord, category)

            Log.d(TAG, "🎙️ Recording started: ${file.absolutePath} (category: $category)")
        } catch (e: Exception) {
            Log.e(TAG, "Recording start failed", e)
            active.set(false)
        }
    }

    fun appendPcmData(bytes: ByteArray, length: Int) {
        if (!active.get() || length <= 0) return

        try {
            dataOut?.write(bytes, 0, length)
            dataBytes += length

            // Flush roughly every ~10 seconds of audio (16kHz * 2 bytes = 32KB/sec → 320KB/10s)
            val flushEveryBytes = SAMPLE_RATE * 2L * 10L
            if ((dataBytes - lastFlushAtBytes) >= flushEveryBytes) {
                dataOut?.flush()
                lastFlushAtBytes = dataBytes
            }
        } catch (e: Exception) {
            Log.e(TAG, "Error appending PCM data", e)
        }
    }

    fun stopAndFinalize(callback: (String?, Long?, String?, String?) -> Unit) {
        if (!active.get()) {
            Log.w(TAG, "Not recording, nothing to finalize")
            callback(null, null, null, null)
            return
        }

        Log.d(TAG, "🛑 Stopping recording and finalizing...")

        thread {
            try {
                // Flush and close output stream
                runCatching { dataOut?.flush() }
                runCatching { dataOut?.close() }
                dataOut = null

                val totalAudioLen = dataBytes.toInt()
                val totalDataLen = totalAudioLen + 36
                val channels = 1
                val byteRate = SAMPLE_RATE * channels * 2

                // Write WAV header
                headerRaf?.let { raf ->
                    try {
                        raf.seek(0)
                        val fos = FileOutputStream(raf.fd)
                        WavFileWriter.writeWavHeader(
                            fos,
                            totalAudioLen,
                            totalDataLen,
                            SAMPLE_RATE,
                            channels,
                            byteRate
                        )
                        fos.flush()
                    } catch (e: Exception) {
                        Log.e(TAG, "Header write failed", e)
                    } finally {
                        runCatching { raf.close() }
                    }
                }

                val elapsed = (System.currentTimeMillis() - startedAtMs).coerceAtLeast(0L)
                val path = currentPath
                val ww = currentWakeWord
                val cat = currentCategory

                // Save to database
                if (!path.isNullOrEmpty() && File(path).exists()) {
                    val fileSize = File(path).length()
                    val durationSeconds = elapsed / 1000.0
                    Log.d(
                        TAG,
                        "📊 Recording stats: ${fileSize / 1024}KB, ${durationSeconds}s, ${dataBytes} bytes"
                    )

                    saveToDatabase(path, ww ?: "unknown", cat ?: "unknown")
                } else {
                    Log.e(TAG, "❌ Recording file not found: $path")
                }

                clearRecordingStatus()

                // Reset state
                active.set(false)
                startedAtMs = 0L
                dataBytes = 0L
                lastFlushAtBytes = 0L
                currentPath = null
                currentWakeWord = null
                currentCategory = null
                headerRaf = null

                Log.d(TAG, "✅ Recording finalized: $path, duration: ${elapsed}ms")
                callback(path, elapsed, ww, cat)
            } catch (e: Exception) {
                Log.e(TAG, "Error finalizing recording", e)
                active.set(false)
                callback(null, null, null, null)
            }
        }
    }

    private fun saveRecordingStatus(filePath: String, wakeWord: String, category: String) {
        context.getSharedPreferences(prefsName, Context.MODE_PRIVATE).edit()
            .putBoolean(K_REC_ACTIVE, true)
            .putLong(K_REC_STARTED_AT, System.currentTimeMillis())
            .putString(K_REC_FILE, filePath)
            .putString(K_REC_PROFILE_ID, profileId ?: "")
            .putString(K_REC_WAKE_WORD, wakeWord)
            .putString(K_REC_CATEGORY, category)
            .apply()
    }

    private fun clearRecordingStatus() {
        context.getSharedPreferences(prefsName, Context.MODE_PRIVATE).edit()
            .putBoolean(K_REC_ACTIVE, false)
            .remove(K_REC_STARTED_AT)
            .remove(K_REC_FILE)
            .remove(K_REC_PROFILE_ID)
            .remove(K_REC_WAKE_WORD)
            .remove(K_REC_CATEGORY)
            .apply()
    }

    private fun saveToDatabase(filePath: String, wakeWord: String, category: String) {
        try {
            val db = BraveHavenDbHelper(context).writableDatabase

            // Build local-time ISO8601 string with up to 6 fractional digits (no 'Z')
            val now = LocalDateTime.now()
            val microTruncated = now.withNano((now.nano / 1000) * 1000)
            val isoLocalUpToMicros: DateTimeFormatter = DateTimeFormatterBuilder()
                .append(DateTimeFormatter.ISO_LOCAL_DATE)
                .appendLiteral('T')
                .appendValue(ChronoField.HOUR_OF_DAY, 2)
                .appendLiteral(':')
                .appendValue(ChronoField.MINUTE_OF_HOUR, 2)
                .appendLiteral(':')
                .appendValue(ChronoField.SECOND_OF_MINUTE, 2)
                .appendFraction(ChronoField.NANO_OF_SECOND, 0, 6, true)
                .toFormatter()
            val lastModifiedAt = microTruncated.format(isoLocalUpToMicros)

            val values = android.content.ContentValues().apply {
                put("evidence_id", UUID.randomUUID().toString())
                put("user_id", "user-id")
                put("profile_id", profileId ?: "")
                put("recording_path", filePath)
                put("wake_word", wakeWord)
                put("wave_forms", null as String?)
                put("is_synced", "false")
                put("last_modified_at", lastModifiedAt)
                put("sync_error", null as String?)
            }

            val rowId = db.insert("evidence", null, values)
            if (rowId != -1L) {
                Log.d(TAG, "✅ Evidence saved to DB: $filePath (rowId=$rowId)")
            } else {
                Log.e(TAG, "❌ Failed to insert evidence into database")
            }
        } catch (e: Exception) {
            Log.e(TAG, "❌ Error saving evidence to database", e)
        }
    }
}
