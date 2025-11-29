package com.mybravehaven.app

import android.content.Context
import android.media.AudioFormat
import android.media.AudioRecord
import android.media.MediaRecorder
import android.os.Build
import android.util.Log
import io.flutter.plugin.common.MethodChannel
import org.vosk.Recognizer
import java.io.File
import java.nio.ByteBuffer
import java.nio.ByteOrder
import kotlin.concurrent.thread
import kotlin.math.min

class AudioRecorder(
    private val context: Context,
    private val filesDir: File,
    private val voskHelper: VoskHelper
) {

    companion object {
        private const val TAG = "AudioRecorder"
        private const val SAMPLE_RATE = VoskHelper.SAMPLE_RATE
        private const val CHANNEL_CONFIG = AudioFormat.CHANNEL_IN_MONO
        private const val AUDIO_FORMAT = AudioFormat.ENCODING_PCM_16BIT
        private const val RECORD_SECONDS = 3
    }

    private var audioRecord: AudioRecord? = null
    private var voskRecognizer: Recognizer? = null
    private var isRecording = false
    private var recordingThread: Thread? = null
    private var methodResult: MethodChannel.Result? = null
    private var currentAudioPath: String? = null

    private val minBuffer = AudioRecord.getMinBufferSize(
        SAMPLE_RATE, CHANNEL_CONFIG, AUDIO_FORMAT
    ).coerceAtLeast(2048)

    private val ioBufferBytes = (minBuffer * 4).coerceAtLeast(32768)

    fun recordAndRecognize(result: MethodChannel.Result) {
        when {
            voskHelper.isModelLoading() -> {
                result.error("MODEL_NOT_READY", "Model is loading", null)
            }

            voskHelper.getModel() == null -> {
                result.error("MODEL_ERROR", "Model failed to load", null)
            }

            isRecording -> {
                result.error("ALREADY_RECORDING", "Recording in progress", null)
            }

            else -> {
                methodResult = result
                currentAudioPath = createAudioFile()
                startRecordingWithVosk()
            }
        }
    }

    private fun createAudioFile(): String {
        val audioDir = File(filesDir, "audio").apply {
            if (!exists()) mkdirs()
        }
        return File(audioDir, "wake_word_${System.currentTimeMillis()}.wav").absolutePath
    }

    private fun startRecordingWithVosk() {
        isRecording = true
        try {
            voskRecognizer = voskHelper.createRecognizer()

            val source =
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N && supportsUnprocessed()) {
                    MediaRecorder.AudioSource.UNPROCESSED
                } else {
                    MediaRecorder.AudioSource.MIC
                }

            audioRecord = createAudioRecord(source)

            if (audioRecord?.state != AudioRecord.STATE_INITIALIZED) {
                methodResult?.error("INIT_ERROR", "AudioRecord init failed", null)
                methodResult = null
                return
            }

            disableAudioProcessing() // safe (checks availability)
            audioRecord?.startRecording()

            recordingThread = thread {
                processAudioStream()
            }
        } catch (e: Exception) {
            Log.e(TAG, "Start recording error", e)
            methodResult?.error("START_ERROR", e.message, null)
            methodResult = null
            isRecording = false
        }
    }

    private fun createAudioRecord(source: Int): AudioRecord {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            AudioRecord.Builder()
                .setAudioSource(source)
                .setAudioFormat(
                    AudioFormat.Builder()
                        .setEncoding(AUDIO_FORMAT)
                        .setSampleRate(SAMPLE_RATE)
                        .setChannelMask(CHANNEL_CONFIG)
                        .build()
                )
                .setBufferSizeInBytes(ioBufferBytes)
                .build()
        } else {
            @Suppress("DEPRECATION")
            AudioRecord(source, SAMPLE_RATE, CHANNEL_CONFIG, AUDIO_FORMAT, ioBufferBytes)
        }
    }

    private fun disableAudioProcessing() {
        runCatching {
            val id = audioRecord?.audioSessionId ?: return
            if (android.media.audiofx.NoiseSuppressor.isAvailable())
                android.media.audiofx.NoiseSuppressor.create(id)?.enabled = false
            if (android.media.audiofx.AutomaticGainControl.isAvailable())
                android.media.audiofx.AutomaticGainControl.create(id)?.enabled = false
            if (android.media.audiofx.AcousticEchoCanceler.isAvailable())
                android.media.audiofx.AcousticEchoCanceler.create(id)?.enabled = false
        }
    }

    private fun processAudioStream() {
        val shortBuf = ShortArray(ioBufferBytes / 2)
        val leBuf = ByteBuffer.allocate(ioBufferBytes).order(ByteOrder.LITTLE_ENDIAN)
        val pcmChunks = ArrayList<ShortArray>()
        var total = 0
        val maxSamples = SAMPLE_RATE * RECORD_SECONDS

        try {
            while (isRecording && total < maxSamples) {
                val toRead = min(shortBuf.size, maxSamples - total)
                val read = readAudioData(shortBuf, toRead)

                if (read > 0) {
                    leBuf.clear()
                    for (i in 0 until read) leBuf.putShort(shortBuf[i])
                    voskRecognizer?.acceptWaveForm(leBuf.array(), read * 2)
                    pcmChunks.add(shortBuf.copyOf(read))
                    total += read
                }
            }

            val text = voskHelper.extractTextFromJson(
                voskRecognizer?.finalResult ?: "{}"
            )
            stopRecording()
            saveAudioToFile(pcmChunks)

            methodResult?.success(
                hashMapOf(
                    "text" to text,
                    "audioPath" to (currentAudioPath ?: "")
                )
            )
            methodResult = null
        } catch (e: Exception) {
            Log.e(TAG, "Recording error", e)
            methodResult?.error("RECORDING_ERROR", e.message, null)
            methodResult = null
            stopRecording()
        }
    }

    private fun readAudioData(buffer: ShortArray, count: Int): Int {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            audioRecord?.read(buffer, 0, count, AudioRecord.READ_BLOCKING) ?: 0
        } else {
            audioRecord?.read(buffer, 0, count) ?: 0
        }
    }

    private fun stopRecording() {
        isRecording = false
        runCatching { audioRecord?.stop() }
        runCatching { audioRecord?.release() }
        audioRecord = null
        voskRecognizer = null
        if (Thread.currentThread() != recordingThread) {
            runCatching { recordingThread?.join(50) }
        }
        recordingThread = null
    }

    private fun saveAudioToFile(chunks: List<ShortArray>) {
        val path = currentAudioPath ?: return
        try {
            WavFileWriter.writeWavFile(path, chunks, SAMPLE_RATE)
        } catch (e: Exception) {
            Log.e(TAG, "Failed to save audio file", e)
        }
    }

    private fun supportsUnprocessed(): Boolean {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            val am = context.getSystemService(Context.AUDIO_SERVICE) as android.media.AudioManager
            am.getProperty(
                android.media.AudioManager.PROPERTY_SUPPORT_AUDIO_SOURCE_UNPROCESSED
            ) == "true"
        } else {
            false
        }
    }
}
