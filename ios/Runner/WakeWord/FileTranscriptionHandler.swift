import Foundation
import Speech
import AVFoundation

class FileTranscriptionHandler {

    private let speechRecognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))

    func transcribeFile(audioPath: String, result: @escaping FlutterResult) {
        print("FileTranscriptionHandler: 📄 Transcribing: \(audioPath)")

        // Check if file exists
        guard FileManager.default.fileExists(atPath: audioPath) else {
            print("FileTranscriptionHandler: ❌ File not found: \(audioPath)")
            result(FlutterError(code: "FILE_NOT_FOUND", message: "Audio file not found: \(audioPath)", details: nil))
            return
        }

        // Check if speech recognizer is available
        guard let recognizer = speechRecognizer, recognizer.isAvailable else {
            print("FileTranscriptionHandler: ❌ Speech recognizer not available")
            result(FlutterError(code: "MODEL_NOT_READY", message: "Speech recognizer not available", details: nil))
            return
        }

        // Check authorization
        let authStatus = SFSpeechRecognizer.authorizationStatus()
        guard authStatus == .authorized else {
            print("FileTranscriptionHandler: ❌ Speech recognition not authorized: \(authStatus.rawValue)")
            result(FlutterError(code: "NOT_AUTHORIZED", message: "Speech recognition not authorized", details: nil))
            return
        }

        // Get file size
        if let attributes = try? FileManager.default.attributesOfItem(atPath: audioPath),
           let fileSize = attributes[.size] as? Int64 {
            print("FileTranscriptionHandler:    Size: \(fileSize) bytes")
        }

        // Create recognition request
        let audioURL = URL(fileURLWithPath: audioPath)
        let request = SFSpeechURLRecognitionRequest(url: audioURL)
        request.shouldReportPartialResults = false
        request.requiresOnDeviceRecognition = false  // Use online for better accuracy

        // Start recognition
        recognizer.recognitionTask(with: request) { [weak self] recognitionResult, error in
            guard let self = self else { return }

            if let error = error {
                print("FileTranscriptionHandler: ❌ Transcription error: \(error.localizedDescription)")
                DispatchQueue.main.async {
                    result(FlutterError(code: "ERROR", message: error.localizedDescription, details: nil))
                }
                return
            }

            if let recognitionResult = recognitionResult, recognitionResult.isFinal {
                let transcript = recognitionResult.bestTranscription.formattedString
                print("FileTranscriptionHandler: ✅ Result: '\(transcript)'")

                DispatchQueue.main.async {
                    result([
                        "text": transcript,
                        "audioPath": audioPath
                    ])
                }
            }
        }
    }
}