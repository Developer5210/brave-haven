import Foundation
import AVFoundation

/// Plays silent audio in background to keep app alive
class SilentAudioPlayer {

    static let shared = SilentAudioPlayer()

    private var audioPlayer: AVAudioPlayer?
    private var isPlaying = false

    private init() {}

    // MARK: - Start Silent Audio

    func startPlaying() {
        guard !isPlaying else {
            print("SilentAudioPlayer: Already playing")
            return
        }

        print("SilentAudioPlayer: 🔇 Starting silent audio playback...")

        do {
            // Generate silent audio buffer
            let silentAudioData = generateSilentAudio(duration: 1.0)

            // Create audio player
            audioPlayer = try AVAudioPlayer(data: silentAudioData)
            audioPlayer?.numberOfLoops = -1  // Infinite loop
            audioPlayer?.volume = 0.0  // Silent
            audioPlayer?.prepareToPlay()

            // Start playing
            let success = audioPlayer?.play() ?? false

            if success {
                isPlaying = true
                print("SilentAudioPlayer: ✅ Silent audio started (infinite loop)")
            } else {
                print("SilentAudioPlayer: ❌ Failed to start silent audio")
            }

        } catch {
            print("SilentAudioPlayer: ❌ Error starting silent audio: \(error)")
        }
    }

    // MARK: - Stop Silent Audio

    func stopPlaying() {
        guard isPlaying else {
            print("SilentAudioPlayer: Not playing")
            return
        }

        print("SilentAudioPlayer: 🛑 Stopping silent audio...")

        audioPlayer?.stop()
        audioPlayer = nil
        isPlaying = false

        print("SilentAudioPlayer: ✅ Silent audio stopped")
    }

    // MARK: - Status

    func isCurrentlyPlaying() -> Bool {
        return isPlaying && (audioPlayer?.isPlaying ?? false)
    }

    // MARK: - Generate Silent Audio

    private func generateSilentAudio(duration: TimeInterval) -> Data {
        let sampleRate: Double = 44100.0
        let channels: Int = 1
        let bitsPerSample: Int = 16
        let byteRate = Int(sampleRate) * channels * (bitsPerSample / 8)

        let numSamples = Int(sampleRate * duration)
        let dataSize = numSamples * (bitsPerSample / 8)

        // Create WAV header
        var header = Data()

        // RIFF header
        header.append("RIFF".data(using: .ascii)!)
        header.append(UInt32(dataSize + 36).littleEndianData)
        header.append("WAVE".data(using: .ascii)!)

        // fmt chunk
        header.append("fmt ".data(using: .ascii)!)
        header.append(UInt32(16).littleEndianData)  // fmt chunk size
        header.append(UInt16(1).littleEndianData)   // PCM format
        header.append(UInt16(channels).littleEndianData)
        header.append(UInt32(sampleRate).littleEndianData)
        header.append(UInt32(byteRate).littleEndianData)
        header.append(UInt16(channels * (bitsPerSample / 8)).littleEndianData)
        header.append(UInt16(bitsPerSample).littleEndianData)

        // data chunk
        header.append("data".data(using: .ascii)!)
        header.append(UInt32(dataSize).littleEndianData)

        // Silent audio data (all zeros)
        let silentData = Data(repeating: 0, count: dataSize)

        return header + silentData
    }
}

// MARK: - Data Extension for Little Endian

extension UInt32 {
    var littleEndianData: Data {
        var value = self.littleEndian
        return Data(bytes: &value, count: MemoryLayout<UInt32>.size)
    }
}

extension UInt16 {
    var littleEndianData: Data {
        var value = self.littleEndian
        return Data(bytes: &value, count: MemoryLayout<UInt16>.size)
    }
}