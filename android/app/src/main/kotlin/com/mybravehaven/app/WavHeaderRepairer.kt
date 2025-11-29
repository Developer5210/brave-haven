package com.mybravehaven.app

import android.util.Log
import java.io.File
import java.io.FileInputStream
import java.io.FileOutputStream
import java.io.RandomAccessFile

object WavHeaderRepairer {
    private const val TAG = "WavHeaderRepairer"
    private const val SAMPLE_RATE = 16000

    fun repairWavHeadersInDirectory(directory: File) {
        try {
            if (!directory.exists()) return

            directory.listFiles { file ->
                file.isFile && file.name.endsWith(".wav", ignoreCase = true)
            }?.forEach { file ->
                repairWavHeader(file)
            }
        } catch (e: Exception) {
            Log.e(TAG, "WAV repair error", e)
        }
    }

    private fun repairWavHeader(file: File) {
        if (file.length() <= 44) return

        try {
            FileInputStream(file).use { fis ->
                val magic = ByteArray(4)
                if (fis.read(magic) == 4) {
                    val riff = String(magic)
                    if (riff != "RIFF") {
                        patchWavHeader(file)
                    }
                }
            }
        } catch (e: Exception) {
            Log.e(TAG, "Failed to check WAV header: ${file.name}", e)
        }
    }

    private fun patchWavHeader(file: File) {
        try {
            val totalAudioLen = (file.length() - 44).toInt().coerceAtLeast(0)
            val totalDataLen = totalAudioLen + 36
            val channels = 1
            val byteRate = SAMPLE_RATE * channels * 2

            RandomAccessFile(file, "rw").use { raf ->
                raf.seek(0)
                val fos = FileOutputStream(raf.fd)

                val header = ByteArray(44)
                fun putLE(index: Int, value: Int) {
                    header[index] = (value and 0xff).toByte()
                    header[index + 1] = ((value shr 8) and 0xff).toByte()
                    header[index + 2] = ((value shr 16) and 0xff).toByte()
                    header[index + 3] = ((value shr 24) and 0xff).toByte()
                }

                "RIFF".toByteArray().copyInto(header, 0)
                putLE(4, totalDataLen)
                "WAVEfmt ".toByteArray().copyInto(header, 8)
                putLE(16, 16)
                header[20] = 1
                header[21] = 0
                header[22] = channels.toByte()
                header[23] = 0
                putLE(24, SAMPLE_RATE)
                putLE(28, byteRate)
                header[32] = (channels * 2).toByte()
                header[33] = 0
                header[34] = 16
                header[35] = 0
                "data".toByteArray().copyInto(header, 36)
                putLE(40, totalAudioLen)

                fos.write(header, 0, 44)
                fos.flush()
            }

            Log.d(TAG, "Patched WAV header: ${file.name}")
        } catch (e: Exception) {
            Log.e(TAG, "Failed to patch WAV header: ${file.name}", e)
        }
    }
}