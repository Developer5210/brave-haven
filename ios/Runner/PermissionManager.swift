import Foundation
import AVFoundation
import Speech
import CoreLocation
import Contacts

class PermissionManager: NSObject {

    private var locationManager: CLLocationManager?
    private var locationPermissionCompletion: ((Bool) -> Void)?

    override init() {
        super.init()
        locationManager = CLLocationManager()
        locationManager?.delegate = self
    }

    // MARK: - Microphone Permission

    func checkMicrophonePermission() -> Bool {
        let status = AVAudioSession.sharedInstance().recordPermission
        let granted = status == .granted
        print("PermissionManager: Microphone permission check: \(granted)")
        return granted
    }

    func requestMicrophonePermission(result: @escaping (Bool) -> Void) {
        AVAudioSession.sharedInstance().requestRecordPermission { granted in
            print("PermissionManager: Microphone permission request result: \(granted)")
            DispatchQueue.main.async {
                result(granted)
            }
        }
    }

    // MARK: - Speech Recognition Permission

    func checkSpeechPermission() -> Bool {
        let status = SFSpeechRecognizer.authorizationStatus()
        let granted = status == .authorized
        print("PermissionManager: Speech permission check: \(granted)")
        return granted
    }

    func requestSpeechPermission(result: @escaping (Bool) -> Void) {
        SFSpeechRecognizer.requestAuthorization { status in
            let granted = status == .authorized
            print("PermissionManager: Speech permission request result: \(granted)")
            DispatchQueue.main.async {
                result(granted)
            }
        }
    }

    // MARK: - Location When In Use Permission

    func checkLocationWhenInUsePermission() -> Bool {
        guard let manager = locationManager else { return false }

        let status = manager.authorizationStatus
        let granted = status == .authorizedWhenInUse || status == .authorizedAlways
        print("PermissionManager: Location When In Use permission check: \(granted)")
        return granted
    }

    func requestLocationWhenInUsePermission(result: @escaping (Bool) -> Void) {
        guard let manager = locationManager else {
            result(false)
            return
        }

        let currentStatus = manager.authorizationStatus

        // If already authorized
        if currentStatus == .authorizedWhenInUse || currentStatus == .authorizedAlways {
            print("PermissionManager: Location When In Use already authorized")
            result(true)
            return
        }

        // If denied or restricted
        if currentStatus == .denied || currentStatus == .restricted {
            print("PermissionManager: Location When In Use denied or restricted")
            result(false)
            return
        }

        // Store completion handler
        locationPermissionCompletion = result

        // Request permission
        print("PermissionManager: Requesting Location When In Use permission")
        manager.requestWhenInUseAuthorization()
    }

    // MARK: - Location Always Permission

    func checkLocationAlwaysPermission() -> Bool {
        guard let manager = locationManager else { return false }

        let status = manager.authorizationStatus
        let granted = status == .authorizedAlways
        print("PermissionManager: Location Always permission check: \(granted)")
        return granted
    }

    func requestLocationAlwaysPermission(result: @escaping (Bool) -> Void) {
        guard let manager = locationManager else {
            result(false)
            return
        }

        let currentStatus = manager.authorizationStatus

        // If already authorized always
        if currentStatus == .authorizedAlways {
            print("PermissionManager: Location Always already authorized")
            result(true)
            return
        }

        // If denied or restricted
        if currentStatus == .denied || currentStatus == .restricted {
            print("PermissionManager: Location Always denied or restricted")
            result(false)
            return
        }

        // Need when-in-use first
        if currentStatus != .authorizedWhenInUse && currentStatus != .authorizedAlways {
            print("PermissionManager: Need when-in-use permission first")
            result(false)
            return
        }

        // Store completion handler
        locationPermissionCompletion = result

        // Request permission
        print("PermissionManager: Requesting Location Always permission")
        manager.requestAlwaysAuthorization()
    }

    // MARK: - Contacts Permission

    func checkContactsPermission() -> Bool {
        let status = CNContactStore.authorizationStatus(for: .contacts)
        let granted = status == .authorized
        print("PermissionManager: Contacts permission check: \(granted)")
        return granted
    }

    func requestContactsPermission(result: @escaping (Bool) -> Void) {
        let store = CNContactStore()
        let currentStatus = CNContactStore.authorizationStatus(for: .contacts)

        // If already authorized
        if currentStatus == .authorized {
            print("PermissionManager: Contacts already authorized")
            result(true)
            return
        }

        // If denied or restricted
        if currentStatus == .denied || currentStatus == .restricted {
            print("PermissionManager: Contacts denied or restricted")
            result(false)
            return
        }

        // Request permission
        print("PermissionManager: Requesting Contacts permission")
        store.requestAccess(for: .contacts) { granted, error in
            if let error = error {
                print("PermissionManager: Contacts permission error: \(error.localizedDescription)")
            }
            print("PermissionManager: Contacts permission request result: \(granted)")
            DispatchQueue.main.async {
                result(granted)
            }
        }
    }

    // MARK: - Check All Permissions

    func checkAllPermissions() -> [String: Bool] {
        return [
            "microphone": checkMicrophonePermission(),
            "speech": checkSpeechPermission(),
            "locationWhenInUse": checkLocationWhenInUsePermission(),
            "locationAlways": checkLocationAlwaysPermission(),
            "contacts": checkContactsPermission()
        ]
    }

    // MARK: - Open App Settings

    func openAppSettings() {
        print("PermissionManager: Opening app settings")
        if let url = URL(string: UIApplication.openSettingsURLString) {
            if UIApplication.shared.canOpenURL(url) {
                UIApplication.shared.open(url, options: [:], completionHandler: nil)
            }
        }
    }

    // MARK: - Dummy method for Android compatibility

    func onRequestPermissionsResult(
        requestCode: Int,
        permissions: [String],
        grantResults: [Int]
    ) -> Bool {
        // iOS doesn't use request codes like Android
        // Permissions are handled via callbacks
        return false
    }
}

// MARK: - CLLocationManagerDelegate

extension PermissionManager: CLLocationManagerDelegate {
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let status = manager.authorizationStatus
        let granted = status == .authorizedWhenInUse || status == .authorizedAlways

        print("PermissionManager: Location authorization changed to: \(status.rawValue)")

        // Call completion handler if we have one
        if let completion = locationPermissionCompletion {
            completion(granted)
            locationPermissionCompletion = nil
        }
    }

    // For iOS 13 and earlier
    func locationManager(_ manager: CLLocationManager, didChangeAuthorization status: CLAuthorizationStatus) {
        let granted = status == .authorizedWhenInUse || status == .authorizedAlways

        print("PermissionManager: Location authorization changed (legacy): \(status.rawValue)")

        if let completion = locationPermissionCompletion {
            completion(granted)
            locationPermissionCompletion = nil
        }
    }
}