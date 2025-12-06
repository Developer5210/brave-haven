import Foundation
import AVFoundation
import UIKit

class WakeWordService {

    static let shared = WakeWordService()

    private var wakeWordDetector: WakeWordDetector?
    private var evidenceRecorder: EvidenceRecorder?
    private var sosHandler: SosHandler?

    private var isRunning = false
    private var selectedProfileId: String?
    private var currentTtlMinutes: Int = 15
    private var stopTimer: Timer?

    // ⭐ NEW: User context fields
    private var userId: String = ""
    private var userName: String = ""
    private var userEmail: String?
    private var userPhone: String?

    private let prefsName = "wakeword_service"

    private init() {
        // ✅ Setup notification observer for audio interruption end
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleAudioInterruptionEnded),
            name: .audioInterruptionEnded,
            object: nil
        )
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    // ⭐ UPDATED: Now accepts user context parameters
    func startService(
        ttlMinutes: Int,
        profileId: String,
        userId: String,
        userName: String,
        userEmail: String?,
        userPhone: String?
    ) {
        guard !isRunning else {
            print("WakeWordService: Already running")
            return
        }

        print("WakeWordService: 🚀 Starting service:")
        print("   ttl=\(ttlMinutes)")
        print("   profileId=\(profileId)")
        print("   👤 User Info:")
        print("      ID: \(userId)")
        print("      Name: \(userName)")
        print("      Email: \(userEmail ?? "")")
        print("      Phone: \(userPhone ?? "")")

        currentTtlMinutes = ttlMinutes
        selectedProfileId = profileId

        // ⭐ NEW: Store user context
        self.userId = userId
        self.userName = userName
        self.userEmail = userEmail
        self.userPhone = userPhone

        isRunning = true

        // Save service status with user context
        saveServiceStatus(ttlMinutes: ttlMinutes, profileId: profileId)

        // Initialize components
        evidenceRecorder = EvidenceRecorder()
        evidenceRecorder?.setProfileId(profileId)

        wakeWordDetector = WakeWordDetector(evidenceRecorder: evidenceRecorder!)

        // ⭐ NEW: Initialize SosHandler with user context
        sosHandler = SosHandler(
            userId: userId,
            userName: userName,
            userEmail: userEmail,
            userPhone: userPhone
        )

        // Set up wake word detection callback
        wakeWordDetector?.onWakeWordDetected = { [weak self] wakeWord, category in
            self?.handleWakeWordDetection(wakeWord: wakeWord, category: category)
        }

        wakeWordDetector?.onModelReady = { [weak self] in
            print("WakeWordService: 🎯 Model ready - starting listening")
            self?.wakeWordDetector?.startListening()
        }

        // Load wake words from database
        loadWakeWords()

        // ✅ CRITICAL: Configure audio session for background service
        AudioSessionManager.shared.configureForBackgroundService()
        AudioSessionManager.shared.setBackgroundServiceActive(true)

        // ✅ NEW: Start silent audio to keep app alive in background
        print("WakeWordService: 🔇 Starting silent audio for background operation...")
        SilentAudioPlayer.shared.startPlaying()

        // Initialize model and start listening
        wakeWordDetector?.initModel { [weak self] in
            print("WakeWordService: Model initialized")
            self?.wakeWordDetector?.startListening()
        }

        // Schedule stop after TTL
        scheduleStop(after: ttlMinutes)

        // ✅ Show notification that service started
        showServiceNotification(
            title: "🛡️ Protection Active",
            body: "Wake word detection running in background"
        )

        print("WakeWordService: ✅ Service started with background audio support")
    }

    func stopService() {
        guard isRunning else {
            print("WakeWordService: Not running")
            return
        }

        print("WakeWordService: 💤 Stopping service")

        isRunning = false
        stopTimer?.invalidate()
        stopTimer = nil

        wakeWordDetector?.stopListening()

        // Stop any ongoing recording
        evidenceRecorder?.stopAndFinalize { _, _, _, _ in
            print("WakeWordService: Evidence recording stopped")
        }

        clearServiceStatus()

        // ✅ Stop silent audio
        print("WakeWordService: 🔇 Stopping silent audio...")
        SilentAudioPlayer.shared.stopPlaying()

        // ✅ Mark background service as inactive
        AudioSessionManager.shared.setBackgroundServiceActive(false)

        // ✅ NOW we can deactivate audio session
        AudioSessionManager.shared.deactivate()

        // ✅ Show notification that service stopped
        showServiceNotification(
            title: "🛑 Protection Stopped",
            body: "Wake word detection is no longer active"
        )

        print("WakeWordService: 👋 Service stopped")
    }

    func getServiceStatus() -> [String: Any] {
        let defaults = UserDefaults.standard
        let running = isRunning
        let ttl = defaults.integer(forKey: "\(prefsName).ttlMinutes")
        let startedAt = defaults.double(forKey: "\(prefsName).startedAt")
        let endsAt = defaults.double(forKey: "\(prefsName).endsAt")
        let profileId = defaults.string(forKey: "\(prefsName).profileId") ?? ""

        var profileName = ""
        if !profileId.isEmpty {
            let db = DatabaseHelper()
            profileName = db.getInterestProfile(byId: profileId)?.name ?? ""
        }

        let now = Date().timeIntervalSince1970 * 1000
        let remainingMinutes = endsAt > now ? Int((endsAt - now) / 60_000) : 0

        return [
            "running": running,
            "ttlMinutes": ttl,
            "startedAt": Int64(startedAt),
            "endsAt": Int64(endsAt),
            "remainingMinutes": remainingMinutes,
            "profileId": profileId,
            "profileName": profileName
        ]
    }

    func getRecordingStatus() -> [String: Any] {
        let defaults = UserDefaults.standard
        let active = defaults.bool(forKey: "\(prefsName).rec_active")
        let startedAt = defaults.double(forKey: "\(prefsName).rec_started_at")
        let filePath = defaults.string(forKey: "\(prefsName).rec_file") ?? ""
        let profileId = defaults.string(forKey: "\(prefsName).rec_profile_id") ?? ""
        let wakeWord = defaults.string(forKey: "\(prefsName).rec_wake_word") ?? ""
        let category = defaults.string(forKey: "\(prefsName).rec_category") ?? ""

        let elapsed = active && startedAt > 0 ? Int64((Date().timeIntervalSince1970 * 1000) - startedAt) : 0

        return [
            "active": active,
            "startedAt": Int64(startedAt),
            "elapsedMs": elapsed,
            "filePath": filePath,
            "profileId": profileId,
            "wakeWord": wakeWord,
            "category": category
        ]
    }

    func stopAndSaveRecording(completion: @escaping ([String: Any]) -> Void) {
        print("WakeWordService: 🛑 Stopping and saving recording")

        evidenceRecorder?.stopAndFinalize { filePath, durationMs, wakeWord, category in
            let result: [String: Any] = [
                "filePath": filePath ?? "",
                "durationMs": durationMs ?? 0,
                "profileId": self.selectedProfileId ?? "",
                "wakeWord": wakeWord ?? "",
                "category": category ?? ""
            ]
            completion(result)
        }
    }

    // MARK: - Private Methods

    private func loadWakeWords() {
        let db = DatabaseHelper()
        let wakeWords = db.getAllWakeWords()

        print("WakeWordService: 📋 Loading \(wakeWords.count) wake words from database")

        for ww in wakeWords {
            print("WakeWordService:   - '\(ww.text)' (\(ww.category))")
        }

        wakeWordDetector?.setPhrases(wakeWords)
    }

    private func handleWakeWordDetection(wakeWord: String, category: String) {
        print("WakeWordService: ✅ 🎯 WAKE WORD DETECTED: '\(wakeWord)' → category='\(category)' | profileId=\(selectedProfileId ?? "nil")")

        let categoryLower = category.lowercased()

        switch categoryLower {
        case "sos":
            print("WakeWordService: 🚨 Triggering SOS handler (no recording)")
            sosHandler?.handleSos(
                wakeWord: wakeWord,
                profileId: selectedProfileId
            )

        case "evidence":
            if evidenceRecorder?.isRecordingActive() == false {
                print("WakeWordService: 🎙️ Starting continuous evidence recording...")
                evidenceRecorder?.startRecording(wakeWord: wakeWord, category: category)
            } else {
                print("WakeWordService: ℹ️ Evidence recording already active; continuing")
            }

        default:
            print("WakeWordService: ⚠️ Unknown category: \(category)")
        }

        // Show local notification
        showWakeWordNotification(wakeWord: wakeWord, category: category)
    }

    private func showWakeWordNotification(wakeWord: String, category: String) {
        let content = UNMutableNotificationContent()
        content.title = "🚨 Wake Word Detected!"
        content.body = "'\(wakeWord)' • \(category)"
        content.sound = .default

        let request = UNNotificationRequest(
            identifier: UUID().uuidString,
            content: content,
            trigger: nil
        )

        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("WakeWordService: Notification error: \(error)")
            }
        }
    }

    // ✅ General service notification
    private func showServiceNotification(title: String, body: String) {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default

        let request = UNNotificationRequest(
            identifier: UUID().uuidString,
            content: content,
            trigger: nil
        )

        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("WakeWordService: Notification error: \(error)")
            }
        }
    }

    private func scheduleStop(after minutes: Int) {
        stopTimer?.invalidate()

        guard minutes > 0 else { return }

        let interval = TimeInterval(minutes * 60)

        stopTimer = Timer.scheduledTimer(withTimeInterval: interval, repeats: false) { [weak self] _ in
            print("WakeWordService: ⏰ TTL reached (\(minutes) min). Stopping service.")
            self?.stopService()
        }
    }

    private func saveServiceStatus(ttlMinutes: Int, profileId: String) {
        let defaults = UserDefaults.standard
        let now = Date().timeIntervalSince1970 * 1000
        let endsAt = now + Double(ttlMinutes * 60_000)

        defaults.set(true, forKey: "\(prefsName).running")
        defaults.set(ttlMinutes, forKey: "\(prefsName).ttlMinutes")
        defaults.set(profileId, forKey: "\(prefsName).profileId")
        defaults.set(now, forKey: "\(prefsName).startedAt")
        defaults.set(endsAt, forKey: "\(prefsName).endsAt")

        // ⭐ NEW: Save user context to SharedPreferences
        defaults.set(userId, forKey: "\(prefsName).userId")
        defaults.set(userName, forKey: "\(prefsName).userName")
        defaults.set(userEmail, forKey: "\(prefsName).userEmail")
        defaults.set(userPhone, forKey: "\(prefsName).userPhone")
    }

    private func clearServiceStatus() {
        let defaults = UserDefaults.standard
        defaults.removeObject(forKey: "\(prefsName).running")
        defaults.removeObject(forKey: "\(prefsName).ttlMinutes")
        defaults.removeObject(forKey: "\(prefsName).profileId")
        defaults.removeObject(forKey: "\(prefsName).startedAt")
        defaults.removeObject(forKey: "\(prefsName).endsAt")

        // ⭐ NEW: Clear user context
        defaults.removeObject(forKey: "\(prefsName).userId")
        defaults.removeObject(forKey: "\(prefsName).userName")
        defaults.removeObject(forKey: "\(prefsName).userEmail")
        defaults.removeObject(forKey: "\(prefsName).userPhone")
    }

    // ✅ Handle audio interruption end (calls, alarms, etc.)
    @objc private func handleAudioInterruptionEnded(notification: Notification) {
        guard isRunning else { return }

        print("WakeWordService: 🔔 Audio interruption ended - resuming...")

        // Restart silent audio if not playing
        if !SilentAudioPlayer.shared.isCurrentlyPlaying() {
            print("WakeWordService: 🔇 Restarting silent audio...")
            SilentAudioPlayer.shared.startPlaying()
        }

        // Restart wake word detection if stopped
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            self?.wakeWordDetector?.startListening()
        }
    }
}