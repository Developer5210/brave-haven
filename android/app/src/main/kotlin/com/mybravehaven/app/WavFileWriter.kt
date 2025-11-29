package com.mybravehaven.app

import java.io.FileOutputStream
import java.nio.ByteBuffer
import java.nio.ByteOrder
import kotlin.math.min

object WavFileWriter {

    fun writeWavFile(
        path: String,
        chunks: List<ShortArray>,
        sampleRate: Int,
        channels: Int = 1
    ) {
        FileOutputStream(path).use { fos ->
            val totalAudioLen = chunks.sumOf { it.size * 2 }
            val totalDataLen = totalAudioLen + 36
            val byteRate = sampleRate * channels * 2

            writeWavHeader(fos, totalAudioLen, totalDataLen, sampleRate, channels, byteRate)

            val bb = ByteBuffer.allocate(64 * 1024).order(ByteOrder.LITTLE_ENDIAN)
            for (sa in chunks) {
                var idx = 0
                while (idx < sa.size) {
                    bb.clear()
                    val take = min(bb.remaining() / 2, sa.size - idx)
                    for (i in 0 until take) {
                        bb.putShort(sa[idx + i])
                    }
                    fos.write(bb.array(), 0, bb.position())
                    idx += take
                }
            }
        }
    }

    fun writeWavHeader(
        out: FileOutputStream,
        totalAudioLen: Int,
        totalDataLen: Int,
        sampleRate: Int,
        channels: Int,
        byteRate: Int
    ) {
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
        putLE(24, sampleRate)
        putLE(28, byteRate)
        header[32] = (channels * 2).toByte()
        header[33] = 0
        header[34] = 16
        header[35] = 0
        "data".toByteArray().copyInto(header, 36)
        putLE(40, totalAudioLen)

        out.write(header, 0, 44)
    }
}