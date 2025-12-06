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

    // ⭐ NEW: Confidence thresholds (matching Android)
    private static let MIN_CONFIDENCE_SOS: Double = 1.0      // 100% for SOS (safety critical)
    private static let MIN_CONFIDENCE_EVIDENCE: Double = 0.8  // 80% for Evidence (more lenient)

    // ⭐ NEW: Store last transcription for confidence checking
    private var lastTranscription: SFTranscription?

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
        lastTranscription = nil  // ⭐ NEW: Reset transcription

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
        lastTranscription = nil  // ⭐ NEW: Clear transcription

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

                // ⭐ NEW: Store transcription for confidence checking
                self.lastTranscription = result.bestTranscription

                // Real-time logging
                if isFinal {
                    print("WakeWordDetector: 📝 FINAL: '\(transcript)'")
                } else {
                    print("WakeWordDetector: 🔊 LISTENING: '\(transcript)'")
                }

                // Process both partial and final results
                self.processTranscript(transcript, transcription: result.bestTranscription)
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

    // ⭐ UPDATED: Now accepts transcription for confidence checking
    private func processTranscript(_ transcript: String, transcription: SFTranscription) {
        let normalized = TextMatcher.normalize(transcript)

        // Try exact match first (instant trigger)
        if let hit = findExactMatch(text: normalized, transcription: transcription) {
            triggerIfNotCoolingDown(phrase: hit, fuzzy: false)
            return
        }

        // Then try fuzzy match (for Evidence)
        if let hit = findFuzzyMatch(text: normalized) {
            triggerIfNotCoolingDown(phrase: hit, fuzzy: true)
        }
    }

    // ⭐ UPDATED: Now checks confidence before accepting match
    private func findExactMatch(text: String, transcription: SFTranscription) -> TextMatcher.Phrase? {
        for phrase in phrases {
            if TextMatcher.wordBoundaryMatch(text: text, phrase: phrase) {
                // ⭐ NEW: Check confidence before accepting
                let confidence = getConfidenceForText(text: phrase.normalized, transcription: transcription)
                let minConfidence = phrase.category.lowercased() == "sos"
                    ? Self.MIN_CONFIDENCE_SOS
                    : Self.MIN_CONFIDENCE_EVIDENCE

                if confidence >= minConfidence {
                    print("WakeWordDetector: ✅ EXACT MATCH '\(phrase.original)' - INSTANT TRIGGER (confidence: \(String(format: "%.1f%%", confidence * 100)))")
                    return phrase
                } else {
                    print("WakeWordDetector: ⚠️ Low confidence rejected: '\(phrase.original)' (confidence: \(String(format: "%.1f%%", confidence * 100)) < \(String(format: "%.1f%%", minConfidence * 100)))")
                }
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
                print("WakeWordDetector: 🤔 FUZZY CANDIDATE '\(phrase.original)' distance=\(bestDistance) ≤ \(threshold) (await confirm)")
                return nil
            }
        }

        return nil
    }

    // ⭐ NEW: Extract confidence for specific text from transcription
    private func getConfidenceForText(text: String, transcription: SFTranscription) -> Double {
        let normalizedTarget = TextMatcher.normalize(text)

        // Build a map of segment words to their confidence
        var segmentConfidences: [(word: String, confidence: Float)] = []

        for segment in transcription.segments {
            let normalizedSegment = TextMatcher.normalize(segment.substring)
            segmentConfidences.append((word: normalizedSegment, confidence: segment.confidence))
        }

        // Split target into tokens
        let targetTokens = normalizedTarget.components(separatedBy: " ").filter { !$0.isEmpty }

        // Find matching segments and calculate average confidence
        var matchingConfidences: [Float] = []

        for token in targetTokens {
            // Find segments that contain this token
            for segment in segmentConfidences {
                if segment.word.contains(token) || token.contains(segment.word) {
                    matchingConfidences.append(segment.confidence)
                    break
                }
            }
        }

        // If we found matching segments, return average confidence
        if !matchingConfidences.isEmpty {
            let avgConfidence = matchingConfidences.reduce(0, +) / Float(matchingConfidences.count)
            return Double(avgConfidence)
        }

        // Fallback: use overall transcription confidence (average of all segments)
        if !transcription.segments.isEmpty {
            let overallConfidence = transcription.segments.map { $0.confidence }.reduce(0, +) / Float(transcription.segments.count)
            return Double(overallConfidence)
        }

        return 0.0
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

    // ✅ METHOD: Restart recognition to clear transcript
    private func restartRecognition() {
        guard isListening else { return }

        print("WakeWordDetector: 🔄 Restarting recognition (clearing transcript)")

        // Cancel current recognition
        recognitionRequest?.endAudio()
        recognitionTask?.cancel()
        recognitionTask = nil
        recognitionRequest = nil
        lastTranscription = nil  // ⭐ NEW: Clear transcription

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