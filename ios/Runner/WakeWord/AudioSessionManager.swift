import Foundation
import AVFoundation

/// Centralized audio session manager with background support
class AudioSessionManager {

    static let shared = AudioSessionManager()

    private var isBackgroundServiceActive = false  // ✅ Track background service state

    private init() {
        // ✅ Setup notification observers
        setupNotificationObservers()
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    // MARK: - Setup Notification Observers

    private func setupNotificationObservers() {
        // Route change observer
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleRouteChange),
            name: AVAudioSession.routeChangeNotification,
            object: nil
        )

        // ✅ Audio interruption observer (calls, alarms, etc.)
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleInterruption),
            name: AVAudioSession.interruptionNotification,
            object: nil
        )

        // ✅ App state observers
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleAppWillResignActive),
            name: UIApplication.willResignActiveNotification,
            object: nil
        )

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleAppDidBecomeActive),
            name: UIApplication.didBecomeActiveNotification,
            object: nil
        )
    }

    // MARK: - Configure for Recording

    /// Configure audio session for recording (microphone input)
    func configureForRecording() {
        do {
            let audioSession = AVAudioSession.sharedInstance()
            try audioSession.setCategory(.record, mode: .measurement, options: [])
            try audioSession.setActive(true, options: .notifyOthersOnDeactivation)
            print("AudioSessionManager: ✅ Configured for RECORDING")
        } catch {
            print("AudioSessionManager: ❌ Failed to configure for recording: \(error)")
        }
    }

    // MARK: - Configure for Playback

    /// Configure audio session for playback (speaker output)
    func configureForPlayback() {
        do {
            let audioSession = AVAudioSession.sharedInstance()

            // ✅ Step 1: Deactivate to reset
            try? audioSession.setActive(false, options: .notifyOthersOnDeactivation)

            // ✅ Step 2: Use .playAndRecord (required for .defaultToSpeaker option)
            try audioSession.setCategory(
                .playAndRecord,
                mode: .default,
                options: [.defaultToSpeaker, .allowBluetooth]
            )

            // ✅ Step 3: Activate the session
            try audioSession.setActive(true, options: .notifyOthersOnDeactivation)

            // ✅ Step 4: Force override to speaker (CRITICAL!)
            try audioSession.overrideOutputAudioPort(.speaker)

            // ✅ Step 5: Verify the route
            let currentRoute = audioSession.currentRoute
            let outputs = currentRoute.outputs.map { $0.portType.rawValue }.joined(separator: ", ")

            print("AudioSessionManager: ✅ Configured for PLAYBACK")
            print("   - Category: \(audioSession.category.rawValue)")
            print("   - Mode: \(audioSession.mode.rawValue)")
            print("   - Output route: \(outputs)")

            // ✅ If not on speaker, force it again
            if !outputs.contains("Speaker") {
                print("   - ⚠️ Not on speaker, forcing again...")
                try audioSession.overrideOutputAudioPort(.speaker)

                let newRoute = audioSession.currentRoute
                let newOutputs = newRoute.outputs.map { $0.portType.rawValue }.joined(separator: ", ")
                print("   - New output route: \(newOutputs)")
            }

        } catch {
            print("AudioSessionManager: ❌ Failed to configure for playback: \(error)")
        }
    }

    // MARK: - Configure for Background Service (NEW - Enhanced)

    /// Configure audio session for background wake word detection with silent audio
    func configureForBackgroundService() {
        do {
            let audioSession = AVAudioSession.sharedInstance()

            // ✅ Use .playAndRecord with background-friendly options
            try audioSession.setCategory(
                .playAndRecord,
                mode: .default,
                options: [
                    .mixWithOthers,           // Allow other audio
                    .allowBluetooth,          // Support Bluetooth
                    .defaultToSpeaker,        // Use speaker by default
                    .duckOthers               // Lower other audio when speaking
                ]
            )

            try audioSession.setActive(true, options: .notifyOthersOnDeactivation)

            // ✅ Mark that background service is active
            isBackgroundServiceActive = true

            print("AudioSessionManager: ✅ Configured for BACKGROUND SERVICE")
            print("   - Category: \(audioSession.category.rawValue)")
            print("   - Options: mixWithOthers, allowBluetooth, defaultToSpeaker")

        } catch {
            print("AudioSessionManager: ❌ Failed to configure for background: \(error)")
        }
    }

    // MARK: - Route Change Handler

    @objc private func handleRouteChange(notification: Notification) {
        guard let userInfo = notification.userInfo,
              let reasonValue = userInfo[AVAudioSessionRouteChangeReasonKey] as? UInt,
              let reason = AVAudioSession.RouteChangeReason(rawValue: reasonValue) else {
            return
        }

        print("AudioSessionManager: 📢 Route changed - reason: \(reason.rawValue)")

        let audioSession = AVAudioSession.sharedInstance()

        // ✅ If we're in playback mode and route changed, force speaker again
        if audioSession.category == .playback || audioSession.category == .playAndRecord {
            let currentRoute = audioSession.currentRoute
            let outputs = currentRoute.outputs.map { $0.portType.rawValue }.joined(separator: ", ")

            print("   - Current outputs: \(outputs)")

            // If not on speaker (and not on headphones), force it
            if !outputs.contains("Speaker") && !outputs.contains("Headphones") && !outputs.contains("Bluetooth") {
                print("   - ⚠️ Route changed away from speaker, forcing back...")
                do {
                    try audioSession.overrideOutputAudioPort(.speaker)
                    print("   - ✅ Forced back to speaker")
                } catch {
                    print("   - ❌ Failed to force speaker: \(error)")
                }
            }
        }
    }

    // MARK: - Audio Interruption Handler (NEW)

    @objc private func handleInterruption(notification: Notification) {
        guard let userInfo = notification.userInfo,
              let typeValue = userInfo[AVAudioSessionInterruptionTypeKey] as? UInt,
              let type = AVAudioSession.InterruptionType(rawValue: typeValue) else {
            return
        }

        print("AudioSessionManager: 🔔 Audio interruption: \(type == .began ? "BEGAN" : "ENDED")")

        switch type {
        case .began:
            // Interruption began (phone call, alarm, etc.)
            print("AudioSessionManager: ⏸️ Audio interrupted (call/alarm)")
            // Audio session will be deactivated automatically
            // Our background service will pause

        case .ended:
            // Interruption ended
            if let optionsValue = userInfo[AVAudioSessionInterruptionOptionKey] as? UInt {
                let options = AVAudioSession.InterruptionOptions(rawValue: optionsValue)

                if options.contains(.shouldResume) {
                    print("AudioSessionManager: ▶️ Should resume audio")

                    // ✅ If background service was active, reconfigure
                    if isBackgroundServiceActive {
                        print("AudioSessionManager: 🔄 Resuming background service...")
                        configureForBackgroundService()

                        // Notify WakeWordService to restart if needed
                        NotificationCenter.default.post(name: .audioInterruptionEnded, object: nil)
                    }
                }
            }

        @unknown default:
            break
        }
    }

    // MARK: - App State Handlers (NEW)

    @objc private func handleAppWillResignActive(notification: Notification) {
        print("AudioSessionManager: 📱 App will resign active (going to background)")

        // ✅ If background service is active, ensure audio session stays active
        if isBackgroundServiceActive {
            print("AudioSessionManager: 🔒 Background service active - keeping audio session alive")
            // Don't deactivate audio session
        }
    }

    @objc private func handleAppDidBecomeActive(notification: Notification) {
        print("AudioSessionManager: 📱 App did become active (foreground)")

        // ✅ Verify audio session is still configured correctly
        if isBackgroundServiceActive {
            logCurrentState()
        }
    }

    // MARK: - Background Service Control (NEW)

    func setBackgroundServiceActive(_ active: Bool) {
        isBackgroundServiceActive = active
        print("AudioSessionManager: 🎯 Background service active: \(active)")
    }

    func isBackgroundServiceRunning() -> Bool {
        return isBackgroundServiceActive
    }

    // MARK: - Deactivate (Modified)

    /// Deactivate audio session (only when service is NOT running)
    func deactivate() {
        // ✅ NEVER deactivate if background service is running
        guard !isBackgroundServiceActive else {
            print("AudioSessionManager: ⚠️ Cannot deactivate - background service is running")
            return
        }

        do {
            let audioSession = AVAudioSession.sharedInstance()
            try audioSession.setActive(false, options: .notifyOthersOnDeactivation)
            print("AudioSessionManager: ✅ Audio session deactivated")
        } catch {
            print("AudioSessionManager: ❌ Failed to deactivate: \(error)")
        }
    }

    // MARK: - Check Current State

    func getCurrentCategory() -> AVAudioSession.Category {
        return AVAudioSession.sharedInstance().category
    }

    func logCurrentState() {
        let audioSession = AVAudioSession.sharedInstance()
        let currentRoute = audioSession.currentRoute
        let outputs = currentRoute.outputs.map { "\($0.portType.rawValue) (\($0.portName))" }.joined(separator: ", ")

        print("AudioSessionManager: 📊 Current State:")
        print("  - Category: \(audioSession.category.rawValue)")
        print("  - Mode: \(audioSession.mode.rawValue)")
        print("  - Outputs: \(outputs)")
        print("  - Is other audio playing: \(audioSession.isOtherAudioPlaying)")
        print("  - Background service active: \(isBackgroundServiceActive)")
    }

    // MARK: - Force Speaker

    func forceSpeakerOutput() {
        do {
            let audioSession = AVAudioSession.sharedInstance()
            try audioSession.overrideOutputAudioPort(.speaker)
            print("AudioSessionManager: ✅ Forced speaker output")
        } catch {
            print("AudioSessionManager: ❌ Failed to force speaker: \(error)")
        }
    }
}

// MARK: - Notification Names

extension Notification.Name {
    static let audioInterruptionEnded = Notification.Name("audioInterruptionEnded")
}