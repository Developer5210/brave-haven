// android/app/src/main/kotlin/com/mybravehaven/app/FileTranscriptionHandler.kt

package com.mybravehaven.app

import android.content.Context
import android.util.Log
import io.flutter.plugin.common.MethodChannel
import java.io.File
import kotlin.concurrent.thread

/**
 * Handles file-based audio transcription using Vosk
 * Optimized for better accuracy
 */
class FileTranscriptionHandler(
    private val context: Context,
    private val voskHelper: VoskHelper
) {
    companion object {
        private const val TAG = "FileTranscription"
    }

    /**
     * Transcribe an existing audio file
     * Returns: Map with "text" and "audioPath"
     */
    fun transcribeFile(audioPath: String, result: MethodChannel.Result) {
        thread {
            try {
                val file = File(audioPath)
                if (!file.exists()) {
                    result.error("FILE_NOT_FOUND", "Audio file not found: $audioPath", null)
                    return@thread
                }

                Log.d(TAG, "📁 Transcribing: $audioPath")
                Log.d(TAG, "   Size: ${file.length()} bytes")

                if (voskHelper.isModelLoading() || voskHelper.getModel() == null) {
                    result.error("MODEL_NOT_READY", "Vosk model not ready", null)
                    return@thread
                }

                val text = transcribeAudioFile(audioPath)

                Log.d(TAG, "✅ Result: '$text'")

                result.success(
                    hashMapOf(
                        "text" to text,
                        "audioPath" to audioPath
                    )
                )
            } catch (e: Exception) {
                Log.e(TAG, "❌ Transcription error", e)
                result.error("ERROR", e.message, null)
            }
        }
    }

    private fun transcribeAudioFile(audioPath: String): String {
        val file = File(audioPath)
        val recognizer = voskHelper.createRecognizer()
            ?: throw Exception("Failed to create Vosk recognizer")

        try {
            file.inputStream().use { input ->
                // Read header to detect format
                val header = ByteArray(44)
                val headerRead = input.read(header)

                // Check if WAV file
                val isWav = headerRead >= 4 &&
                        header[0] == 'R'.code.toByte() &&
                        header[1] == 'I'.code.toByte() &&
                        header[2] == 'F'.code.toByte() &&
                        header[3] == 'F'.code.toByte()

                Log.d(TAG, "   Format: ${if (isWav) "WAV" else "Unknown/Raw PCM"}")

                // If not WAV, reset to beginning
                if (!isWav && headerRead > 0) {
                    input.close()
                    return processAudioFile(file, recognizer, skipHeader = false)
                }

                // Continue from current position (after WAV header)
                return processAudioStream(input, recognizer)
            }
        } catch (e: Exception) {
            Log.e(TAG, "File processing error", e)
            throw e
        }
    }

    private fun processAudioFile(
        file: File,
        recognizer: org.vosk.Recognizer,
        skipHeader: Boolean
    ): String {
        file.inputStream().use { input ->
            if (skipHeader) {
                input.skip(44)
            }
            return processAudioStream(input, recognizer)
        }
    }

    private fun processAudioStream(
        input: java.io.InputStream,
        recognizer: org.vosk.Recognizer
    ): String {
        // Use smaller buffer for better word boundary detection
        val buffer = ByteArray(2048)
        var bytesRead: Int
        var totalBytes = 0
        val intermediateResults = mutableListOf<String>()

        while (input.read(buffer).also { bytesRead = it } != -1) {
            totalBytes += bytesRead

            // Feed audio to recognizer
            val complete = recognizer.acceptWaveForm(buffer, bytesRead)

            if (complete) {
                // Extract intermediate result
                val json = recognizer.result ?: "{}"
                val text = voskHelper.extractTextFromJson(json)

                if (text.isNotEmpty()) {
                    intermediateResults.add(text)
                    Log.d(TAG, "   Intermediate: '$text'")
                }
            }
        }

        Log.d(TAG, "   Total bytes: $totalBytes")

        // Get final result
        val finalJson = recognizer.finalResult ?: "{}"
        val finalText = voskHelper.extractTextFromJson(finalJson)

        // Combine all results
        val allResults = if (finalText.isNotEmpty()) {
            intermediateResults + finalText
        } else {
            intermediateResults
        }

        val combinedText = allResults
            .filter { it.isNotEmpty() }
            .joinToString(" ")
            .trim()

        Log.d(TAG, "   Combined: '$combinedText'")

        return combinedText
    }
}