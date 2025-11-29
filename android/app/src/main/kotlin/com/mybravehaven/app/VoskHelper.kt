package com.mybravehaven.app

import android.content.Context
import android.util.Log
import org.json.JSONObject
import org.vosk.Model
import org.vosk.Recognizer
import java.io.File
import java.io.FileOutputStream
import kotlin.concurrent.thread

class VoskHelper(
    private val context: Context,
    private val filesDir: File
) {
    companion object {
        private const val TAG = "VoskHelper"
        private const val MODEL_DIR = "vosk-model-small-en-us-0.15"
        const val SAMPLE_RATE = 16000
    }

    private var voskModel: Model? = null

    @Volatile
    private var isModelLoading = true

    fun isModelLoading(): Boolean = isModelLoading

    fun getModel(): Model? = voskModel

    fun createRecognizer(): Recognizer? {
        return voskModel?.let { model ->
            Recognizer(model, SAMPLE_RATE.toFloat()).apply {
                try {
                    setMaxAlternatives(1)
                    setWords(true)
                } catch (_: Exception) {
                }
            }
        }
    }

    fun initModel(onComplete: (Boolean) -> Unit) {
        isModelLoading = true
        thread {
            try {
                val modelDir = File(filesDir, MODEL_DIR)
                if (!modelDir.exists()) {
                    extractModelFromAssets(modelDir)
                }
                check(modelDir.isDirectory) { "Model directory not found after extraction" }

                voskModel = Model(modelDir.absolutePath)
                isModelLoading = false

                // Run callback on main thread
                android.os.Handler(android.os.Looper.getMainLooper()).post {
                    onComplete(true)
                }
                Log.d(TAG, "✅ Vosk model loaded")
            } catch (e: Exception) {
                isModelLoading = false

                // Run callback on main thread
                android.os.Handler(android.os.Looper.getMainLooper()).post {
                    onComplete(false)
                }
                Log.e(TAG, "❌ Vosk init error", e)
            }
        }
    }

    private fun extractModelFromAssets(targetDir: File) {
        targetDir.mkdirs()
        copyAssetFolder(context.assets, MODEL_DIR, targetDir.absolutePath)
        Log.d(TAG, "Model extracted to: ${targetDir.absolutePath}")
    }

    private fun copyAssetFolder(
        am: android.content.res.AssetManager,
        src: String,
        dst: String
    ) {
        val list = am.list(src)
        if (list.isNullOrEmpty()) return copyAssetFile(am, src, dst)
        File(dst).mkdirs()
        list.forEach { copyAssetFolder(am, "$src/$it", "$dst/$it") }
    }

    private fun copyAssetFile(
        am: android.content.res.AssetManager,
        src: String,
        dst: String
    ) {
        am.open(src).use { input ->
            FileOutputStream(dst).use { out ->
                val buf = ByteArray(16 * 1024)
                var n: Int
                while (input.read(buf).also { n = it } != -1) {
                    out.write(buf, 0, n)
                }
            }
        }
    }

    fun extractTextFromJson(json: String): String {
        return try {
            val obj = JSONObject(json)
            var text = obj.optString("text", "").trim()

            if (text.isEmpty()) {
                val alts = obj.optJSONArray("alternatives")
                if (alts != null && alts.length() > 0) {
                    text = alts.getJSONObject(0).optString("text", "").trim()
                }
            }

            if (text.isEmpty()) {
                val words = obj.optJSONArray("result")
                if (words != null && words.length() > 0) {
                    val sb = StringBuilder()
                    for (i in 0 until words.length()) {
                        val w = words.getJSONObject(i).optString("word", "").trim()
                        if (w.isNotEmpty()) sb.append(w).append(' ')
                    }
                    text = sb.toString().trim()
                }
            }
            text
        } catch (_: Exception) {
            ""
        }
    }
}