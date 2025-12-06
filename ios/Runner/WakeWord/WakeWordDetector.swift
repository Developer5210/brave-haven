import Foundation
import AVFoundation
import Speech

class WakeWordDetector: NSObject {

    private let audioEngine = AVAudioEngine()
    private let speechRecognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private let evidenceRecorder: EvidenceRecorder

    private var isListening = false
    private var phrases: [TextMatcher.Phrase] = []

    private var lastTriggerTime: TimeInterval = 0
    private var lastTriggerKey: String?
    private let triggerCooldown: TimeInterval = 5.0

    // Fuzzy matching state (for evidence only)
    private var lastFuzzyTime: TimeInterval = 0
    private var lastFuzzyKey: String?

    var onWakeWordDetected: ((String, String) -> Void)?
    var onModelReady: (() -> Void)?

    init(evidenceRecorder: EvidenceRecorder) {
        self.evidenceRecorder = evidenceRecorder
        super.init()
    }

    func setPhrases(_ wakeWords: [DatabaseHelper.WakeWord]) {
        phrases = wakeWords.compactMap { ww in
            TextMatcher.createPhrase(original: ww.text, category: ww.category)
        }
        .sorted { $0.tokenCount > $1.tokenCount }

        print("WakeWordDetector: Loaded \(phrases.count) phrases: \(phrases.map { "\($0.original)(\($0.category))" }.joined(separator: ", "))")
    }

    func initModel(completion: @escaping () -> Void) {
        print("WakeWordDetector: Speech recognizer available: \(speechRecognizer?.isAvailable ?? false)")

        DispatchQueue.main.async {
            completion()
            self.onModelReady?()
        }
    }

    func startListening() {
        guard !isListening else {
            print("WakeWordDetector: Already listening")
            return
        }

        guard speechRecognizer?.isAvailable == true else {
            print("WakeWordDetector: Speech recognizer not available")
            return
        }

        isListening = true
        lastTriggerTime = 0
        lastTriggerKey = nil
        lastFuzzyTime = 0
        lastFuzzyKey = nil

        do {
            try setupAudioSession()
            try startRecognition()
            print("WakeWordDetector: 🎧 Listening started. Phrases: \(phrases.map { $0.original })")
        } catch {
            print("WakeWordDetector: Error starting listening: \(error)")
            isListening = false
        }
    }

    func stopListening() {
        guard isListening else { return }

        print("WakeWordDetector: Stopping listening...")

        isListening = false

        // Stop audio engine first
        if audioEngine.isRunning {
            audioEngine.stop()
        }

        // Remove tap
        audioEngine.inputNode.removeTap(onBus: 0)

        // Stop recognition
        recognitionRequest?.endAudio()
        recognitionTask?.cancel()
        recognitionTask = nil
        recognitionRequest = nil

        print("WakeWordDetector: Listening stopped")
    }

    private func setupAudioSession() throws {
        let audioSession = AVAudioSession.sharedInstance()
        try audioSession.setCategory(.record, mode: .measurement, options: [])
        try audioSession.setActive(true, options: .notifyOthersOnDeactivation)
    }

    private func startRecognition() throws {
        // Cancel any ongoing recognition
        recognitionTask?.cancel()
        recognitionTask = nil

        // Create recognition request
        recognitionRequest = SFSpeechAudioBufferRecognitionRequest()
        guard let recognitionRequest = recognitionRequest else {
            throw NSError(domain: "WakeWordDetector", code: 1, userInfo: [NSLocalizedDescriptionKey: "Unable to create recognition request"])
        }

        recognitionRequest.shouldReportPartialResults = true
        recognitionRequest.requiresOnDeviceRecognition = false  // ✅ Use online

        // Start recognition task
        recognitionTask = speechRecognizer?.recognitionTask(with: recognitionRequest) { [weak self] result, error in
            guard let self = self else { return }

            if let error = error {
                let nsError = error as NSError
                // Only log non-cancellation errors
                if nsError.code != 301 { // 301 = cancelled
                    print("WakeWordDetector: Recognition error: \(error)")
                }
                return
            }

            if let result = result {
                let transcript = result.bestTranscription.formattedString
                let isFinal = result.isFinal

                // Real-time logging
                if isFinal {
                    print("WakeWordDetector: 📝 FINAL: '\(transcript)'")
                } else {
                    print("WakeWordDetector: 🔊 LISTENING: '\(transcript)'")
                }

                // Process both partial and final results
                self.processTranscript(transcript, segments: result.bestTranscription.segments)
            }
        }

        // Remove any existing tap first
        let inputNode = audioEngine.inputNode
        inputNode.removeTap(onBus: 0)

        let recordingFormat = inputNode.outputFormat(forBus: 0)

        inputNode.installTap(onBus: 0, bufferSize: 4096, format: recordingFormat) { [weak self] buffer, time in
            guard let self = self, self.isListening else { return }
            self.recognitionRequest?.append(buffer)
        }

        // Stop engine if already running
        if audioEngine.isRunning {
            audioEngine.stop()
        }

        audioEngine.prepare()
        try audioEngine.start()
    }

    private func processTranscript(_ transcript: String, segments: [SFTranscriptionSegment]) {
        let normalized = TextMatcher.normalize(transcript)

        // Try exact match first (instant trigger)
        if let hit = findExactMatch(text: normalized, segments: segments) {
            triggerIfNotCoolingDown(phrase: hit, fuzzy: false)
            return
        }

        // Then try fuzzy match (for Evidence)
        if let hit = findFuzzyMatch(text: normalized) {
            triggerIfNotCoolingDown(phrase: hit, fuzzy: true)
        }
    }

    private func findExactMatch(text: String, segments: [SFTranscriptionSegment]) -> TextMatcher.Phrase? {
        for phrase in phrases {
            if TextMatcher.wordBoundaryMatch(text: text, phrase: phrase) {
                print("WakeWordDetector: ✅ EXACT MATCH '\(phrase.original)' - INSTANT TRIGGER")
                return phrase
            }
        }
        return nil
    }

    private func findFuzzyMatch(text: String) -> TextMatcher.Phrase? {
        var bestPhrase: TextMatcher.Phrase?
        var bestDistance = Int.max

        for phrase in phrases {
            // Only fuzzy match for evidence
            guard phrase.category.lowercased() == "evidence" else { continue }

            let distance = TextMatcher.minDistanceToPhrase(text: text, phrase: phrase)
            if distance < bestDistance {
                bestDistance = distance
                bestPhrase = phrase
            }
        }

        guard let phrase = bestPhrase else { return nil }

        let threshold = TextMatcher.fuzzyThreshold(for: phrase)
        let key = phrase.normalized

        if bestDistance <= threshold {
            let now = Date().timeIntervalSince1970

            // Double-confirm fuzzy matches
            if lastFuzzyKey == key && (now - lastFuzzyTime) < 2.0 {
                print("WakeWordDetector: 🎯 FUZZY CONFIRMED '\(phrase.original)' distance=\(bestDistance) ≤ \(threshold)")
                lastFuzzyKey = nil
                lastFuzzyTime = 0
                return phrase
            } else {
                lastFuzzyKey = key
                lastFuzzyTime = now
                print("WakeWordDetector: 🤏 FUZZY CANDIDATE '\(phrase.original)' distance=\(bestDistance) ≤ \(threshold) (await confirm)")
                return nil
            }
        }

        return nil
    }

    private func triggerIfNotCoolingDown(phrase: TextMatcher.Phrase, fuzzy: Bool) {
        let now = Date().timeIntervalSince1970

        // ✅ For Evidence: Check if already recording
        if phrase.category.lowercased() == "evidence" {
            if evidenceRecorder.isRecordingActive() {
                print("WakeWordDetector: ⏸️ Evidence recording already active - skipping")
                // ✅ Still restart recognition to clear transcript
                restartRecognition()
                return
            }
        }

        // ✅ Cooldown check
        if now - lastTriggerTime < triggerCooldown && lastTriggerKey == phrase.normalized {
            print("WakeWordDetector: ⏸️ Cooldown active for '\(phrase.original)' - skipping")
            return
        }

        lastTriggerTime = now
        lastTriggerKey = phrase.normalized

        print("WakeWordDetector: 🎯 Wake word TRIGGERED: '\(phrase.original)' (category: \(phrase.category))\(fuzzy ? " [fuzzy]" : "")")

        // ✅ Trigger callback
        onWakeWordDetected?(phrase.original, phrase.category)

        // ✅ CRITICAL: Restart recognition to clear transcript
        restartRecognition()
    }

    // ✅ NEW METHOD: Restart recognition to clear transcript
    private func restartRecognition() {
        guard isListening else { return }

        print("WakeWordDetector: 🔄 Restarting recognition (clearing transcript)")

        // Cancel current recognition
        recognitionRequest?.endAudio()
        recognitionTask?.cancel()
        recognitionTask = nil
        recognitionRequest = nil

        // Small delay then restart
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
            guard let self = self, self.isListening else { return }

            do {
                try self.startRecognition()
                print("WakeWordDetector: ✅ Recognition restarted")
            } catch {
                print("WakeWordDetector: ❌ Error restarting recognition: \(error)")
            }
        }
    }
}