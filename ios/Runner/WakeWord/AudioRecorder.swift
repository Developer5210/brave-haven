import Foundation
import AVFoundation
import Speech

class AudioRecorder: NSObject {

    private var audioEngine: AVAudioEngine?  // ✅ Made optional for recreation
    private var speechRecognizer: SFSpeechRecognizer?  // ✅ Made optional for recreation
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?

    private var isRecording = false
    private var recordedSamples: [Int16] = []
    private var audioFilePath: String?
    private var completion: ((String, String) -> Void)?
    private var finalTranscript: String = ""

    private let recordDuration: TimeInterval = 3.0
    private var recordTimer: Timer?

    private static let SAMPLE_RATE = 16000

    override init() {
        super.init()
        // ✅ Initialize here
        initializeComponents()
    }

    // ✅ NEW: Initialize/Reinitialize components
    private func initializeComponents() {
        print("AudioRecorder: 🔄 Initializing components...")

        // Create fresh instances
        audioEngine = AVAudioEngine()
        speechRecognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))

        print("AudioRecorder: ✅ Components initialized")
    }

    // ✅ NEW: Full reset between recordings
    private func resetComponents() {
        print("AudioRecorder: 🧹 Resetting all components...")

        // Stop and cleanup audio engine
        if let engine = audioEngine {
            if engine.isRunning {
                engine.stop()
            }
            engine.inputNode.removeTap(onBus: 0)
        }

        // Cancel recognition
        recognitionTask?.cancel()
        recognitionTask = nil
        recognitionRequest = nil

        // Clear data
        recordedSamples.removeAll()
        audioFilePath = nil
        finalTranscript = ""

        // ✅ CRITICAL: Recreate components for next use
        audioEngine = nil
        speechRecognizer = nil

        initializeComponents()

        print("AudioRecorder: ✅ Reset complete")
    }

    func recordAndRecognize(completion: @escaping (String, String) -> Void) {
        guard !isRecording else {
            print("AudioRecorder: Already recording")
            completion("", "")
            return
        }

        // ✅ Check speech recognizer availability
        guard let recognizer = speechRecognizer, recognizer.isAvailable else {
            print("AudioRecorder: ❌ Speech recognizer not available")
            completion("", "")
            return
        }

        // ✅ Check authorization
        let authStatus = SFSpeechRecognizer.authorizationStatus()
        guard authStatus == .authorized else {
            print("AudioRecorder: ❌ Speech recognition not authorized: \(authStatus.rawValue)")
            completion("", "")
            return
        }

        self.completion = completion
        self.isRecording = true
        self.recordedSamples.removeAll()
        self.finalTranscript = ""

        // Create audio file path
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let audioDir = documentsPath.appendingPathComponent("audio")
        try? FileManager.default.createDirectory(at: audioDir, withIntermediateDirectories: true)
        let timestamp = Int(Date().timeIntervalSince1970 * 1000)
        let audioPath = audioDir.appendingPathComponent("wake_word_\(timestamp).wav")
        self.audioFilePath = audioPath.path

        print("AudioRecorder: Starting 3-second recording...")

        do {
            // ✅ Configure for recording
            AudioSessionManager.shared.configureForRecording()

            // ✅ Small delay for audio session to stabilize
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { [weak self] in
                guard let self = self else { return }

                do {
                    try self.startRecording()

                    // Schedule timer to stop after 3 seconds
                    self.recordTimer = Timer.scheduledTimer(withTimeInterval: self.recordDuration, repeats: false) { [weak self] _ in
                        self?.stopRecording()
                    }
                } catch {
                    print("AudioRecorder: Error starting recording: \(error)")
                    self.isRecording = false
                    self.resetComponents()  // ✅ Reset on error
                    completion("", "")
                }
            }
        } catch {
            print("AudioRecorder: Error configuring audio session: \(error)")
            isRecording = false
            resetComponents()  // ✅ Reset on error
            completion("", "")
        }
    }

    private func startRecording() throws {
        print("AudioRecorder: 🎙️ startRecording() called")

        // ✅ Cancel any ongoing recognition (should be none, but double-check)
        recognitionTask?.cancel()
        recognitionTask = nil
        recognitionRequest = nil

        // ✅ Create fresh recognition request
        recognitionRequest = SFSpeechAudioBufferRecognitionRequest()
        guard let recognitionRequest = recognitionRequest else {
            throw NSError(domain: "AudioRecorder", code: 1, userInfo: [NSLocalizedDescriptionKey: "Unable to create recognition request"])
        }

        recognitionRequest.shouldReportPartialResults = true
        recognitionRequest.requiresOnDeviceRecognition = false

        // ✅ Start recognition task with error handling
        recognitionTask = speechRecognizer?.recognitionTask(with: recognitionRequest) { [weak self] result, error in
            guard let self = self else { return }

            if let error = error {
                let nsError = error as NSError
                // Only log non-cancellation errors
                if nsError.code != 203 && nsError.code != 301 {  // 203 = retry, 301 = cancelled
                    print("AudioRecorder: ⚠️ Recognition error: \(error.localizedDescription)")
                }
            }

            if let result = result {
                let transcript = result.bestTranscription.formattedString
                self.finalTranscript = transcript
                print("AudioRecorder: Partial transcript: '\(transcript)'")
            }
        }

        // ✅ Ensure audio engine exists
        guard let audioEngine = audioEngine else {
            throw NSError(domain: "AudioRecorder", code: 2, userInfo: [NSLocalizedDescriptionKey: "Audio engine not initialized"])
        }

        // ✅ Setup audio engine
        let inputNode = audioEngine.inputNode
        let recordingFormat = inputNode.outputFormat(forBus: 0)

        print("AudioRecorder: 🎙️ Recording format:")
        print("   - Sample rate: \(recordingFormat.sampleRate) Hz")
        print("   - Channels: \(recordingFormat.channelCount)")
        print("   - Target rate: \(Self.SAMPLE_RATE) Hz")

        // ✅ Remove any existing tap first
        inputNode.removeTap(onBus: 0)

        inputNode.installTap(onBus: 0, bufferSize: 4096, format: recordingFormat) { [weak self] buffer, time in
            guard let self = self else { return }

            // Send to speech recognizer
            self.recognitionRequest?.append(buffer)

            // Convert to Int16 samples for WAV file
            self.convertBufferToSamples(buffer: buffer)
        }

        audioEngine.prepare()
        try audioEngine.start()

        print("AudioRecorder: ✅ Recording started")
    }

    private func convertBufferToSamples(buffer: AVAudioPCMBuffer) {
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

    private func stopRecording() {
        guard isRecording else { return }

        print("AudioRecorder: Stopping recording...")

        recordTimer?.invalidate()
        recordTimer = nil

        // ✅ Stop audio engine first
        if let engine = audioEngine, engine.isRunning {
            engine.stop()
            engine.inputNode.removeTap(onBus: 0)
        }

        // ✅ Finalize recognition
        recognitionRequest?.endAudio()

        isRecording = false

        // Wait a bit for final recognition result
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            guard let self = self else { return }

            let transcript = self.finalTranscript

            print("AudioRecorder: Final transcript: '\(transcript)'")
            print("AudioRecorder: Recorded \(self.recordedSamples.count) samples")

            // Save to WAV file
            self.saveToWavFile()

            // ✅ CRITICAL: Configure audio session for playback IMMEDIATELY after recording
            AudioSessionManager.shared.configureForPlayback()

            // ✅ Give the audio session time to stabilize
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { [weak self] in
                guard let self = self else { return }

                let finalPath = self.audioFilePath ?? ""

                if !finalPath.isEmpty {
                    print("AudioRecorder: ✅ Final audio path: \(finalPath)")
                }

                // Return result
                self.completion?(transcript, finalPath)
                self.completion = nil

                // ✅ CRITICAL: Full reset for next recording
                self.resetComponents()
            }
        }
    }

    private func saveToWavFile() {
        guard let path = audioFilePath, !recordedSamples.isEmpty else {
            print("AudioRecorder: No samples to save")
            return
        }

        do {
            try WavFileWriter.writeWavFile(
                path: path,
                samples: recordedSamples,
                sampleRate: Self.SAMPLE_RATE,
                channels: 1
            )
            print("AudioRecorder: ✅ Saved WAV file: \(path)")
        } catch {
            print("AudioRecorder: Error saving WAV file: \(error)")
        }
    }
}