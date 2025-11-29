import Foundation
import AVFoundation

class WavFileWriter {

    static func writeWavFile(
        path: String,
        samples: [Int16],
        sampleRate: Int,
        channels: Int = 1
    ) throws {
        let totalAudioLen = samples.count * 2
        let totalDataLen = totalAudioLen + 36
        let byteRate = sampleRate * channels * 2

        let fileURL = URL(fileURLWithPath: path)
        guard let outputStream = OutputStream(url: fileURL, append: false) else {
            throw NSError(domain: "WavFileWriter", code: 1, userInfo: [NSLocalizedDescriptionKey: "Cannot create output stream"])
        }

        outputStream.open()
        defer { outputStream.close() }

        // Write WAV header
        try writeWavHeader(
            stream: outputStream,
            totalAudioLen: totalAudioLen,
            totalDataLen: totalDataLen,
            sampleRate: sampleRate,
            channels: channels,
            byteRate: byteRate
        )

        // Write audio data
        let data = Data(bytes: samples, count: totalAudioLen)
        _ = data.withUnsafeBytes { (bytes: UnsafeRawBufferPointer) -> Int in
            guard let baseAddress = bytes.baseAddress else { return 0 }
            return outputStream.write(baseAddress.assumingMemoryBound(to: UInt8.self), maxLength: totalAudioLen)
        }
    }

    static func writeWavHeader(
        stream: OutputStream,
        totalAudioLen: Int,
        totalDataLen: Int,
        sampleRate: Int,
        channels: Int,
        byteRate: Int
    ) throws {
        var header = Data(count: 44)

        // RIFF header
        header[0..<4] = "RIFF".data(using: .ascii)!
        header[4..<8] = withUnsafeBytes(of: UInt32(totalDataLen).littleEndian) { Data($0) }
        header[8..<12] = "WAVE".data(using: .ascii)!

        // fmt chunk
        header[12..<16] = "fmt ".data(using: .ascii)!
        header[16..<20] = withUnsafeBytes(of: UInt32(16).littleEndian) { Data($0) }
        header[20..<22] = withUnsafeBytes(of: UInt16(1).littleEndian) { Data($0) }  // PCM
        header[22..<24] = withUnsafeBytes(of: UInt16(channels).littleEndian) { Data($0) }
        header[24..<28] = withUnsafeBytes(of: UInt32(sampleRate).littleEndian) { Data($0) }
        header[28..<32] = withUnsafeBytes(of: UInt32(byteRate).littleEndian) { Data($0) }
        header[32..<34] = withUnsafeBytes(of: UInt16(channels * 2).littleEndian) { Data($0) }
        header[34..<36] = withUnsafeBytes(of: UInt16(16).littleEndian) { Data($0) }  // bits per sample

        // data chunk
        header[36..<40] = "data".data(using: .ascii)!
        header[40..<44] = withUnsafeBytes(of: UInt32(totalAudioLen).littleEndian) { Data($0) }

        _ = header.withUnsafeBytes { (bytes: UnsafeRawBufferPointer) -> Int in
            guard let baseAddress = bytes.baseAddress else { return 0 }
            return stream.write(baseAddress.assumingMemoryBound(to: UInt8.self), maxLength: 44)
        }
    }

    static func repairWavHeader(path: String) {
        let fileURL = URL(fileURLWithPath: path)

        guard let fileHandle = try? FileHandle(forUpdating: fileURL) else {
            print("WavFileWriter: Cannot open file for repair: \(path)")
            return
        }

        defer { fileHandle.closeFile() }

        do {
            let fileSize = try fileHandle.seekToEnd()
            guard fileSize > 44 else { return }

            let totalAudioLen = Int(fileSize) - 44
            let totalDataLen = totalAudioLen + 36
            let channels = 1
            let sampleRate = 16000
            let byteRate = sampleRate * channels * 2

            // Seek to beginning and write header
            fileHandle.seek(toFileOffset: 0)

            var header = Data(count: 44)
            header[0..<4] = "RIFF".data(using: .ascii)!
            header[4..<8] = withUnsafeBytes(of: UInt32(totalDataLen).littleEndian) { Data($0) }
            header[8..<12] = "WAVE".data(using: .ascii)!
            header[12..<16] = "fmt ".data(using: .ascii)!
            header[16..<20] = withUnsafeBytes(of: UInt32(16).littleEndian) { Data($0) }
            header[20..<22] = withUnsafeBytes(of: UInt16(1).littleEndian) { Data($0) }
            header[22..<24] = withUnsafeBytes(of: UInt16(channels).littleEndian) { Data($0) }
            header[24..<28] = withUnsafeBytes(of: UInt32(sampleRate).littleEndian) { Data($0) }
            header[28..<32] = withUnsafeBytes(of: UInt32(byteRate).littleEndian) { Data($0) }
            header[32..<34] = withUnsafeBytes(of: UInt16(channels * 2).littleEndian) { Data($0) }
            header[34..<36] = withUnsafeBytes(of: UInt16(16).littleEndian) { Data($0) }
            header[36..<40] = "data".data(using: .ascii)!
            header[40..<44] = withUnsafeBytes(of: UInt32(totalAudioLen).littleEndian) { Data($0) }

            fileHandle.write(header)
            print("WavFileWriter: Repaired WAV header for: \(path)")
        } catch {
            print("WavFileWriter: Error repairing WAV: \(error)")
        }
    }
}