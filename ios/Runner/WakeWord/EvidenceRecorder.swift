import Foundation
import AVFoundation

class EvidenceRecorder: NSObject {

    private let audioEngine = AVAudioEngine()
    private var isRecording = false
    private var recordedSamples: [Int16] = []
    private var audioFilePath: String?
    private var startTime: Date?
    private var currentWakeWord: String?
    private var currentCategory: String?
    private var profileId: String?

    private let prefsName = "wakeword_service"
    private static let SAMPLE_RATE = 16000

    func setProfileId(_ id: String?) {
        self.profileId = id
        print("EvidenceRecorder: Profile ID updated: \(id ?? "nil")")
    }

    func isRecordingActive() -> Bool {
        return isRecording
    }

    func startRecording(wakeWord: String, category: String) {
        guard !isRecording else {
            print("EvidenceRecorder: Already recording, ignoring duplicate start request")
            return
        }

        print("EvidenceRecorder: 🎙️ Starting recording for '\(wakeWord)' (\(category))")

        // Create file path
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let evidenceDir = documentsPath.appendingPathComponent("evidence")
        try? FileManager.default.createDirectory(at: evidenceDir, withIntermediateDirectories: true)

        let timestamp = Int(Date().timeIntervalSince1970 * 1000)
        let categoryPrefix = category.lowercased() == "sos" ? "sos" : "evidence"
        let fileName = "\(categoryPrefix)_\(timestamp).wav"
        let audioPath = evidenceDir.appendingPathComponent(fileName)

        self.audioFilePath = audioPath.path
        self.currentWakeWord = wakeWord
        self.currentCategory = category
        self.startTime = Date()
        self.recordedSamples.removeAll()
        self.isRecording = true

        // Save recording status to shared preferences
        saveRecordingStatus(filePath: audioPath.path, wakeWord: wakeWord, category: category)

        do {
            // ✅ Configure for recording
            AudioSessionManager.shared.configureForRecording()
            try startAudioEngine()
        } catch {
            print("EvidenceRecorder: Error starting recording: \(error)")
            isRecording = false
            clearRecordingStatus()
        }
    }

    private func startAudioEngine() throws {
        let inputNode = audioEngine.inputNode
        let recordingFormat = inputNode.outputFormat(forBus: 0)

        print("EvidenceRecorder: 🎙️ Recording format:")
        print("   - Sample rate: \(recordingFormat.sampleRate) Hz")
        print("   - Channels: \(recordingFormat.channelCount)")
        print("   - Target rate: \(Self.SAMPLE_RATE) Hz")

        inputNode.installTap(onBus: 0, bufferSize: 4096, format: recordingFormat) { [weak self] buffer, time in
            guard let self = self, self.isRecording else { return }
            self.appendPcmData(buffer: buffer)
        }

        audioEngine.prepare()
        try audioEngine.start()

        print("EvidenceRecorder: Audio engine started")
    }

    private func appendPcmData(buffer: AVAudioPCMBuffer) {
        guard let channelData = buffer.floatChannelData else { return }

        let inputSampleRate = buffer.format.sampleRate
        let outputSampleRate = Double(Self.SAMPLE_RATE)

        let channelDataValue = channelData.pointee
        let frameLength = Int(buffer.frameLength)

        // Resample to 16kHz if input is different
        if inputSampleRate != outputSampleRate {
            let ratio = inputSampleRate / outputSampleRate
            let outputFrameCount = Int(Double(frameLength) / ratio)

            for i in 0..<outputFrameCount {
                let inputIndex = Int(Double(i) * ratio)
                if inputIndex < frameLength {
                    let sample = channelDataValue[inputIndex]
                    let clampedSample = max(-1.0, min(1.0, sample))
                    let int16Sample = Int16(clampedSample * 32767.0)
                    recordedSamples.append(int16Sample)
                }
            }
        } else {
            // No resampling needed
            let channelDataValueArray = stride(from: 0, to: frameLength, by: buffer.stride).map { channelDataValue[$0] }

            let int16Samples = channelDataValueArray.map { sample -> Int16 in
                let clampedSample = max(-1.0, min(1.0, sample))
                return Int16(clampedSample * 32767.0)
            }

            recordedSamples.append(contentsOf: int16Samples)
        }
    }

    func stopAndFinalize(completion: @escaping (String?, Int64?, String?, String?) -> Void) {
        guard isRecording else {
            print("EvidenceRecorder: Not recording, nothing to finalize")
            completion(nil, nil, nil, nil)
            return
        }

        print("EvidenceRecorder: 🛑 Stopping and finalizing...")

        isRecording = false

        // Stop audio engine
        audioEngine.stop()
        audioEngine.inputNode.removeTap(onBus: 0)

        let elapsed = startTime.map { Int64(Date().timeIntervalSince($0) * 1000) } ?? 0
        let wavPath = audioFilePath
        let wakeWord = currentWakeWord
        let category = currentCategory

        // Save to WAV file
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else {
                completion(nil, nil, nil, nil)
                return
            }

            if let wavPath = wavPath, !self.recordedSamples.isEmpty {
                do {
                    // Save WAV file
                    try WavFileWriter.writeWavFile(
                        path: wavPath,
                        samples: self.recordedSamples,
                        sampleRate: Self.SAMPLE_RATE,
                        channels: 1
                    )

                    let fileSize = (try? FileManager.default.attributesOfItem(atPath: wavPath)[.size] as? Int64) ?? 0
                    let durationSeconds = Double(elapsed) / 1000.0

                    print("EvidenceRecorder: 📊 Recording stats: \(fileSize / 1024)KB, \(durationSeconds)s, \(self.recordedSamples.count) samples")

                    let finalPath = wavPath

                    print("EvidenceRecorder: ✅ Final audio path: \(finalPath)")

                    // Save to database with WAV path
                    self.saveToDatabase(path: finalPath, wakeWord: wakeWord ?? "unknown", category: category ?? "unknown")

                    self.clearRecordingStatus()

                    // ✅ IMPORTANT: Reset state to allow new recordings
                    self.resetState()

                    // ✅ CRITICAL: Configure audio session for playback IMMEDIATELY after recording
                    DispatchQueue.main.async {
                        AudioSessionManager.shared.configureForPlayback()

                        // ✅ Give the audio session time to stabilize
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                            print("EvidenceRecorder: ✅ Recording finalized: \(finalPath), duration: \(elapsed)ms")
                            print("EvidenceRecorder: ✅ Ready for next recording")
                            completion(finalPath, elapsed, wakeWord, category)
                        }
                    }

                } catch {
                    print("EvidenceRecorder: Error saving WAV: \(error)")

                    self.clearRecordingStatus()
                    self.resetState()

                    DispatchQueue.main.async {
                        completion(nil, nil, nil, nil)
                    }
                }
            } else {
                self.clearRecordingStatus()
                self.resetState()

                DispatchQueue.main.async {
                    completion(nil, nil, nil, nil)
                }
            }
        }
    }

    // ✅ NEW: Reset state to allow new recordings
    private func resetState() {
        recordedSamples.removeAll()
        audioFilePath = nil
        currentWakeWord = nil
        currentCategory = nil
        startTime = nil
        print("EvidenceRecorder: State reset complete")
    }

    private func saveRecordingStatus(filePath: String, wakeWord: String, category: String) {
        let defaults = UserDefaults.standard
        defaults.set(true, forKey: "\(prefsName).rec_active")
        defaults.set(Date().timeIntervalSince1970 * 1000, forKey: "\(prefsName).rec_started_at")
        defaults.set(filePath, forKey: "\(prefsName).rec_file")
        defaults.set(profileId ?? "", forKey: "\(prefsName).rec_profile_id")
        defaults.set(wakeWord, forKey: "\(prefsName).rec_wake_word")
        defaults.set(category, forKey: "\(prefsName).rec_category")
    }

    private func clearRecordingStatus() {
        let defaults = UserDefaults.standard
        defaults.removeObject(forKey: "\(prefsName).rec_active")
        defaults.removeObject(forKey: "\(prefsName).rec_started_at")
        defaults.removeObject(forKey: "\(prefsName).rec_file")
        defaults.removeObject(forKey: "\(prefsName).rec_profile_id")
        defaults.removeObject(forKey: "\(prefsName).rec_wake_word")
        defaults.removeObject(forKey: "\(prefsName).rec_category")
    }

    private func saveToDatabase(path: String, wakeWord: String, category: String) {
        let db = DatabaseHelper()
        let success = db.insertEvidence(
            userId: "user-id",
            profileId: profileId ?? "",
            recordingPath: path,
            wakeWord: wakeWord
        )

        if success {
            print("EvidenceRecorder: ✅ Evidence saved to DB: \(path)")
        } else {
            print("EvidenceRecorder: ❌ Failed to save evidence to DB")
        }
    }
}