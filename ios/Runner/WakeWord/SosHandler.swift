import Foundation
import CoreLocation
import FirebaseFunctions

class SosHandler: NSObject, CLLocationManagerDelegate {

    private let locationManager = CLLocationManager()
    private var currentLocation: CLLocation?

    override init() {
        super.init()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
    }

    func handleSos(wakeWord: String, profileId: String?, sosMessage: String) {
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else { return }

            let db = DatabaseHelper()
            let contacts = db.getAllTrustedContacts().filter { !($0.phone ?? "").isEmpty }

            guard !contacts.isEmpty else {
                print("SosHandler: No trusted contacts found")
                return
            }

            // Get location
            self.requestLocation()

            // Wait a bit for location
            Thread.sleep(forTimeInterval: 2.0)

            let lat = self.currentLocation?.coordinate.latitude ?? 0.0
            let lng = self.currentLocation?.coordinate.longitude ?? 0.0
            let address = self.getAddressFromLocation(lat: lat, lng: lng)

            let message = sosMessage.isEmpty ? "Emergency assistance needed!" : sosMessage
            let profileDetails = profileId.flatMap { db.getInterestProfile(byId: $0) }

            print("SosHandler: Preparing messages for \(contacts.count) contacts")

            var messages: [[String: Any]] = []

            for contact in contacts {
                let includeLocation = contact.shareLocation
                let includeProfile = contact.shareProfileDetails

                let messageBody = self.buildSosMessage(
                    sosMessage: message,
                    wakeWord: wakeWord,
                    latitude: lat,
                    longitude: lng,
                    address: address,
                    includeLocation: includeLocation,
                    profileDetails: profileDetails,
                    includeProfile: includeProfile
                )

                print("SosHandler: SOS → id=\(contact.id) phone=\(contact.phone ?? "") type=\(contact.contactType ?? "") location=\(includeLocation) profile=\(includeProfile)")

                messages.append([
                    "recipientId": contact.id,
                    "recipientName": contact.name ?? "",
                    "phone": contact.phone ?? "",
                    "contactType": contact.contactType ?? "sms",
                    "message": messageBody
                ])
            }

            // Store local SOS history
            self.storeLocalSosHistory(
                db: db,
                profileId: profileId ?? "",
                message: message,
                wakeWord: wakeWord,
                contacts: contacts,
                lat: lat,
                lng: lng,
                address: address
            )

            // Send via Firebase
            self.sendSosViaFirebase(messages: messages, profileId: profileId, wakeWord: wakeWord)
        }
    }

    private func requestLocation() {
        locationManager.requestLocation()
    }

    // MARK: - CLLocationManagerDelegate

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        currentLocation = locations.last
        print("SosHandler: Location updated: \(currentLocation?.coordinate.latitude ?? 0), \(currentLocation?.coordinate.longitude ?? 0)")
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("SosHandler: Location error: \(error)")
    }

    // MARK: - Message Building

    private func buildSosMessage(
        sosMessage: String,
        wakeWord: String,
        latitude: Double,
        longitude: Double,
        address: String?,
        includeLocation: Bool,
        profileDetails: DatabaseHelper.InterestProfile?,
        includeProfile: Bool
    ) -> String {
        var message = "🚨 EMERGENCY ALERT 🚨\n\n"
        message += sosMessage
        message += "\n\nTriggered by: \"\(wakeWord)\""

        if includeLocation && latitude != 0.0 && longitude != 0.0 {
            message += "\n\n📍 LOCATION:\n"
            message += "Coordinates: \(latitude), \(longitude)\n"
            message += "Google Maps: https://www.google.com/maps?q=\(latitude),\(longitude)"

            if let address = address, !address.isEmpty {
                message += "\nAddress: \(address)"
            }
        }

        if includeProfile, let profile = profileDetails {
            message += "\n\n👤 PROFILE DETAILS:\n"

            if let name = profile.name, !name.isEmpty {
                message += "Name: \(name)\n"
            }
            if let gender = profile.gender, !gender.isEmpty {
                message += "Gender: \(gender)\n"
            }
            if let phone = profile.phone, !phone.isEmpty {
                message += "Phone: \(phone)\n"
            }
            if let email = profile.email, !email.isEmpty {
                message += "Email: \(email)\n"
            }
            if let address = profile.address, !address.isEmpty {
                message += "Address: \(address)\n"
            }

            if !profile.socialLinks.isEmpty {
                message += "Social links:\n"
                for link in profile.socialLinks {
                    message += "• \(link.name): \(link.link)\n"
                }
            }

            if let imageUrl = profile.imageUrl, !imageUrl.isEmpty {
                message += "Image: \(imageUrl)\n"
            }
        }

        message += "\n\n⚠️ This is an automated emergency alert."

        return message
    }

    private func getAddressFromLocation(lat: Double, lng: Double) -> String? {
        guard lat != 0.0 && lng != 0.0 else { return nil }

        let location = CLLocation(latitude: lat, longitude: lng)
        let geocoder = CLGeocoder()
        var addressString: String?

        let semaphore = DispatchSemaphore(value: 0)

        geocoder.reverseGeocodeLocation(location) { placemarks, error in
            defer { semaphore.signal() }

            if let error = error {
                print("SosHandler: Geocoding error: \(error)")
                return
            }

            if let placemark = placemarks?.first {
                var components: [String] = []

                if let name = placemark.name { components.append(name) }
                if let thoroughfare = placemark.thoroughfare { components.append(thoroughfare) }
                if let locality = placemark.locality { components.append(locality) }
                if let administrativeArea = placemark.administrativeArea { components.append(administrativeArea) }
                if let country = placemark.country { components.append(country) }

                addressString = components.joined(separator: ", ")
            }
        }

        _ = semaphore.wait(timeout: .now() + 3.0)

        return addressString
    }

    // MARK: - Database Storage

    private func storeLocalSosHistory(
        db: DatabaseHelper,
        profileId: String,
        message: String,
        wakeWord: String,
        contacts: [DatabaseHelper.TrustedContact],
        lat: Double,
        lng: Double,
        address: String?
    ) {
        // Build recipients JSON
        var recipientsArray: [[String: String]] = []

        for contact in contacts {
            recipientsArray.append([
                "id": contact.id,
                "name": contact.name ?? "",
                "phone": contact.phone ?? "",
                "contactType": contact.contactType ?? "sms"
            ])
        }

        guard let jsonData = try? JSONSerialization.data(withJSONObject: recipientsArray),
              let jsonString = String(data: jsonData, encoding: .utf8) else {
            print("SosHandler: Failed to serialize recipients JSON")
            return
        }

        let success = db.insertSosHistory(
            userId: "user-id",
            profileId: profileId,
            message: message,
            wakeWord: wakeWord,
            sentToJson: jsonString,
            lat: lat,
            lng: lng,
            address: address
        )

        print("SosHandler: Local SOS stored: \(success ? "✅" : "❌")")
    }

    // MARK: - Firebase Function

    private func sendSosViaFirebase(messages: [[String: Any]], profileId: String?, wakeWord: String) {
        let functions = Functions.functions(region: "us-central1")

        let summary = messages.map { msg -> String in
            let phone = maskPhone(msg["phone"] as? String)
            let type = msg["contactType"] as? String ?? "sms"
            return "\(phone):\(type)"
        }.joined(separator: ", ")

        print("SosHandler: sendSosViaFirebase → \(messages.count) msg(s): \(summary)")

        let data: [String: Any] = ["messages": messages]

        functions.httpsCallable("sendSosAlert").call(data) { result, error in
            if let error = error {
                print("SosHandler: ❌ Firebase Function Failed: \(error)")
                return
            }

            guard let data = result?.data as? [String: Any] else {
                print("SosHandler: ❌ Invalid response data")
                return
            }

            let totalSent = data["totalSent"] as? Int ?? 0
            let totalFailed = data["totalFailed"] as? Int ?? 0

            print("SosHandler: Function result: sent=\(totalSent) failed=\(totalFailed)")

            if let results = data["results"] as? [[String: Any]] {
                for (index, result) in results.enumerated() {
                    let phone = result["phone"] as? String
                    let sms = result["sms"] as? [String: Any]
                    let whatsapp = result["whatsapp"] as? [String: Any]

                    print("SosHandler:   [\(index)] phone=\(self.maskPhone(phone))")
                    self.logChannelResult(label: "SMS", result: sms)
                    self.logChannelResult(label: "WA", result: whatsapp)
                }
            }

            if totalSent > 0 {
                print("SosHandler: ✅ SOS sent to \(totalSent) contact(s)")
                self.updateLocalSosAsDelivered(profileId: profileId ?? "", wakeWord: wakeWord)
            } else {
                print("SosHandler: ⚠️ All SOS sends failed. Failed: \(totalFailed)")
            }
        }
    }

    private func logChannelResult(label: String, result: [String: Any]?) {
        guard let result = result else {
            print("SosHandler:     \(label): null")
            return
        }

        let success = result["success"] as? Bool ?? false
        let sid = result["sid"] as? String ?? ""
        let status = result["status"] as? String ?? ""
        let error = result["error"] as? String ?? ""

        print("SosHandler:     \(label): success=\(success) sid=\(sid) status=\(status) error=\(error)")
    }

    private func updateLocalSosAsDelivered(profileId: String, wakeWord: String) {
        let db = DatabaseHelper()
        let success = db.markSosAsDelivered(profileId: profileId, wakeWord: wakeWord)

        if success {
            print("SosHandler: ✅ Marked SOS as delivered")
        } else {
            print("SosHandler: ❌ Failed to mark SOS as delivered")
        }
    }

    private func maskPhone(_ phone: String?) -> String {
        guard let phone = phone, !phone.isEmpty else { return "∅" }

        if phone.count > 6 {
            let prefix = String(phone.prefix(phone.count - 6))
            return prefix + "••••••"
        }

        return phone
    }
}