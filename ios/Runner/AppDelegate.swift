import UIKit
import Flutter
import AVFoundation
import Speech
import FirebaseCore
import FirebaseFunctions
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate {

    private var methodChannel: FlutterMethodChannel?
    private var transcriptionChannel: FlutterMethodChannel?  // ✅ NEW: Add this
    private var permissionChannel: FlutterMethodChannel?
    private var manualSosChannel: FlutterMethodChannel?
    private var audioRecorder: AudioRecorder?
    private var permissionManager: PermissionManager?
    private var fileTranscriptionHandler: FileTranscriptionHandler?  // ✅ NEW: Add this

    override func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {

        // Firebase initialization
        FirebaseApp.configure()

        // ✅ Request notification permissions
        requestNotificationPermissions()

        // Setup Flutter Method Channel
        guard let controller = window?.rootViewController as? FlutterViewController else {
            return super.application(application, didFinishLaunchingWithOptions: launchOptions)
        }

        // Audio method channel
        methodChannel = FlutterMethodChannel(
            name: "com.wakeword.detector/audio",
            binaryMessenger: controller.binaryMessenger
        )

        // ✅ NEW: Transcription method channel
        transcriptionChannel = FlutterMethodChannel(
            name: "com.wakeword.detector/transcription",
            binaryMessenger: controller.binaryMessenger
        )

        // Permission method channel
        permissionChannel = FlutterMethodChannel(
            name: "com.wakeword.detector/permissions",
            binaryMessenger: controller.binaryMessenger
        )

        // Manual SOS method channel
        manualSosChannel = FlutterMethodChannel(
            name: "com.mybravehaven.app/manual_sos",
            binaryMessenger: controller.binaryMessenger
        )

        // Initialize helpers
        audioRecorder = AudioRecorder()
        permissionManager = PermissionManager()
        fileTranscriptionHandler = FileTranscriptionHandler()  // ✅ NEW: Add this

        // Setup method call handler for audio
        methodChannel?.setMethodCallHandler { [weak self] (call, result) in
            self?.handleAudioMethodCall(call: call, result: result)
        }

        // ✅ NEW: Setup method call handler for transcription
        transcriptionChannel?.setMethodCallHandler { [weak self] (call, result) in
            self?.handleTranscriptionMethodCall(call: call, result: result)
        }

        // Setup method call handler for permissions
        permissionChannel?.setMethodCallHandler { [weak self] (call, result) in
            self?.handlePermissionMethodCall(call: call, result: result)
        }

        // Setup method call handler for manual SOS
        manualSosChannel?.setMethodCallHandler { [weak self] (call, result) in
            self?.handleManualSosMethodCall(call: call, result: result)
        }

        // ✅ Check if service was running before app closed/crashed
        checkAndResumeService()

        // Check if model is ready (Speech framework is always ready if permissions granted)
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
            let isReady = SFSpeechRecognizer.authorizationStatus() == .authorized
            self?.methodChannel?.invokeMethod(
                isReady ? "onModelReady" : "onModelError",
                arguments: isReady
            )
        }

        GeneratedPluginRegistrant.register(with: self)
        return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }

    // ✅ NEW: Handle transcription method calls
    private func handleTranscriptionMethodCall(call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "transcribeFile":
            guard let args = call.arguments as? [String: Any],
                  let audioPath = args["audioPath"] as? String else {
                result(FlutterError(code: "INVALID_PATH", message: "Audio path is required", details: nil))
                return
            }

            fileTranscriptionHandler?.transcribeFile(audioPath: audioPath, result: result)

        default:
            result(FlutterMethodNotImplemented)
        }
    }

    private func handleAudioMethodCall(call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "isModelReady":
            let isReady = SFSpeechRecognizer.authorizationStatus() == .authorized
            result(isReady)

        case "recordAndRecognize":
            audioRecorder?.recordAndRecognize { [weak self] text, audioPath in
                DispatchQueue.main.async {
                    result([
                        "text": text,
                        "audioPath": audioPath
                    ])
                }
            }

        case "startListeningService":
            if let args = call.arguments as? [String: Any] {
                let ttlMinutes = args["ttlMinutes"] as? Int ?? 15
                let profileId = args["profileId"] as? String ?? ""

                let userId = args["userId"] as? String ?? ""
                let userName = args["userName"] as? String ?? "Unknown User"
                let userEmail = args["userEmail"] as? String
                let userPhone = args["userPhone"] as? String

                print("AppDelegate: Starting service with user context:")
                print("   userId: \(userId)")
                print("   userName: \(userName)")
                print("   userEmail: \(userEmail ?? "")")
                print("   userPhone: \(userPhone ?? "")")

                WakeWordService.shared.startService(
                    ttlMinutes: ttlMinutes,
                    profileId: profileId,
                    userId: userId,
                    userName: userName,
                    userEmail: userEmail,
                    userPhone: userPhone
                )
                result(nil)
            } else {
                result(FlutterError(code: "INVALID_ARGS", message: "Invalid arguments", details: nil))
            }

        case "stopListeningService":
            WakeWordService.shared.stopService()
            result(nil)

        case "getServiceStatus":
            let status = WakeWordService.shared.getServiceStatus()
            result(status)

        case "getRecordingStatus":
            let status = WakeWordService.shared.getRecordingStatus()
            result(status)

        case "stopAndSaveRecording":
            WakeWordService.shared.stopAndSaveRecording { recordingResult in
                DispatchQueue.main.async {
                    result(recordingResult)
                }
            }

        default:
            result(FlutterMethodNotImplemented)
        }
    }

    private func handleManualSosMethodCall(call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "triggerManualSos":
            do {
                guard let args = call.arguments as? [String: Any] else {
                    result(FlutterError(code: "INVALID_ARGS", message: "Invalid arguments", details: nil))
                    return
                }

                let userId = args["userId"] as? String ?? ""
                let userName = args["userName"] as? String ?? "Unknown User"
                let userEmail = args["userEmail"] as? String
                let userPhone = args["userPhone"] as? String

                print("AppDelegate: Manual SOS triggered:")
                print("   userId: \(userId)")
                print("   userName: \(userName)")

                let sosHandler = SosHandler(
                    userId: userId,
                    userName: userName,
                    userEmail: userEmail,
                    userPhone: userPhone
                )

                sosHandler.handleSos(
                    wakeWord: "MANUAL_SOS",
                    profileId: "manual-sos"
                )

                result([
                    "success": true,
                    "message": "SOS triggered successfully"
                ])

                print("AppDelegate: ✅ Manual SOS handler invoked successfully")
            } catch {
                print("AppDelegate: ❌ Manual SOS error: \(error)")
                result(FlutterError(code: "SOS_ERROR", message: error.localizedDescription, details: nil))
            }

        default:
            result(FlutterMethodNotImplemented)
        }
    }

    private func handlePermissionMethodCall(call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let manager = permissionManager else {
            result(FlutterError(code: "NO_MANAGER", message: "Permission manager not initialized", details: nil))
            return
        }

        switch call.method {
        case "checkMicrophonePermission":
            result(manager.checkMicrophonePermission())

        case "requestMicrophonePermission":
            manager.requestMicrophonePermission(result: result)

        case "checkSpeechPermission":
            result(manager.checkSpeechPermission())

        case "requestSpeechPermission":
            manager.requestSpeechPermission(result: result)

        case "checkLocationWhenInUsePermission":
            result(manager.checkLocationWhenInUsePermission())

        case "requestLocationWhenInUsePermission":
            manager.requestLocationWhenInUsePermission(result: result)

        case "checkLocationAlwaysPermission":
            result(manager.checkLocationAlwaysPermission())

        case "requestLocationAlwaysPermission":
            manager.requestLocationAlwaysPermission(result: result)

        case "checkContactsPermission":
            result(manager.checkContactsPermission())

        case "requestContactsPermission":
            manager.requestContactsPermission(result: result)

        case "checkAllPermissions":
            result(manager.checkAllPermissions())

        case "openAppSettings":
            manager.openAppSettings()
            result(nil)

        default:
            result(FlutterMethodNotImplemented)
        }
    }

    private func requestNotificationPermissions() {
        let center = UNUserNotificationCenter.current()
        center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if let error = error {
                print("AppDelegate: Notification permission error: \(error)")
            } else if granted {
                print("AppDelegate: ✅ Notification permission granted")
            } else {
                print("AppDelegate: ⚠️ Notification permission denied")
            }
        }
    }

    private func checkAndResumeService() {
        let status = WakeWordService.shared.getServiceStatus()

        guard let wasRunning = status["running"] as? Bool,
              !wasRunning,
              let endsAt = status["endsAt"] as? Int64,
              endsAt > 0 else {
            return
        }

        let now = Int64(Date().timeIntervalSince1970 * 1000)

        if now < endsAt {
            let remainingMinutes = Int((endsAt - now) / 60_000)
            print("AppDelegate: ⚠️ Service was running but stopped (remaining: \(remainingMinutes) min)")
            showResumeServiceNotification(remainingMinutes: remainingMinutes)
        }
    }

    private func showResumeServiceNotification(remainingMinutes: Int) {
        let content = UNMutableNotificationContent()
        content.title = "🛡️ Protection Paused"
        content.body = "Wake word detection stopped. Tap to resume (\(remainingMinutes) min remaining)"
        content.sound = .default
        content.categoryIdentifier = "RESUME_SERVICE"

        let request = UNNotificationRequest(
            identifier: "resume_service",
            content: content,
            trigger: nil
        )

        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("AppDelegate: Resume notification error: \(error)")
            }
        }
    }

    override func applicationWillResignActive(_ application: UIApplication) {
        print("AppDelegate: 📱 App will resign active (going to background)")
    }

    override func applicationDidEnterBackground(_ application: UIApplication) {
        print("AppDelegate: 📱 App entered background")

        let status = WakeWordService.shared.getServiceStatus()
        if let running = status["running"] as? Bool, running {
            print("AppDelegate: ✅ Service running in background with silent audio")
        }
    }

    override func applicationWillEnterForeground(_ application: UIApplication) {
        print("AppDelegate: 📱 App will enter foreground")
    }

    override func applicationDidBecomeActive(_ application: UIApplication) {
        print("AppDelegate: 📱 App became active")
        AudioSessionManager.shared.logCurrentState()
    }

    override func applicationWillTerminate(_ application: UIApplication) {
        print("AppDelegate: 💀 App will terminate")

        let status = WakeWordService.shared.getServiceStatus()
        if let running = status["running"] as? Bool, running {
            WakeWordService.shared.stopService()

            let content = UNMutableNotificationContent()
            content.title = "⚠️ Protection Stopped"
            content.body = "App was closed. Open app to restart wake word detection."
            content.sound = .default

            let request = UNNotificationRequest(
                identifier: "service_terminated",
                content: content,
                trigger: UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
            )

            UNUserNotificationCenter.current().add(request, withCompletionHandler: nil)
        }
    }
}