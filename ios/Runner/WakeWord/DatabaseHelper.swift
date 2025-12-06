import Foundation
import SQLite3

class DatabaseHelper {

    private var db: OpaquePointer?
    private let dbPath: String

    struct WakeWord {
        let text: String
        let category: String
        let audioPath: String
    }

    // ✅ UPDATED: Added sosMessage and shareable fields
    struct TrustedContact {
        let id: String
        let name: String?
        let phone: String?
        let contactType: String?
        let shareLocation: Bool
        let shareProfileDetails: Bool
        let sosMessage: String?      // ⭐ NEW: Individual SOS message per contact
        let shareable: Bool           // ⭐ NEW: Filter for shareable contacts
    }

    struct SocialLink {
        let name: String
        let link: String
    }

    struct InterestProfile {
        let id: String
        let name: String?
        let email: String?
        let phone: String?
        let gender: String?
        let imageUrl: String?
        let address: String?
        let socialLinks: [SocialLink]
    }

    init() {
        // Get the path to Flutter's database
        let fileManager = FileManager.default
        let documentsURL = fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]
        dbPath = documentsURL.appendingPathComponent("brave_haven.db").path

        print("DatabaseHelper: Database path: \(dbPath)")
        openDatabase()
    }

    deinit {
        closeDatabase()
    }

    private func openDatabase() {
        if sqlite3_open(dbPath, &db) != SQLITE_OK {
            print("DatabaseHelper: Error opening database")
        } else {
            print("DatabaseHelper: Database opened successfully")
        }
    }

    private func closeDatabase() {
        if db != nil {
            sqlite3_close(db)
            db = nil
        }
    }

    // MARK: - Wake Words

    func getAllWakeWords() -> [WakeWord] {
        var wakeWords: [WakeWord] = []

        let query = "SELECT text, category, audio_path FROM wake_words ORDER BY last_modified_at DESC"
        var statement: OpaquePointer?

        guard sqlite3_prepare_v2(db, query, -1, &statement, nil) == SQLITE_OK else {
            print("DatabaseHelper: Error preparing wake words query")
            return wakeWords
        }

        while sqlite3_step(statement) == SQLITE_ROW {
            let text = String(cString: sqlite3_column_text(statement, 0))
            let category = String(cString: sqlite3_column_text(statement, 1))
            let audioPath = String(cString: sqlite3_column_text(statement, 2))

            if !text.isEmpty {
                wakeWords.append(WakeWord(text: text, category: category, audioPath: audioPath))
            }
        }

        sqlite3_finalize(statement)
        print("DatabaseHelper: Loaded \(wakeWords.count) wake words")
        return wakeWords
    }

    // MARK: - Trusted Contacts

    // ✅ UPDATED: Now fetches sos_message and shareable, filters by shareable='true'
    func getAllTrustedContacts() -> [TrustedContact] {
        var contacts: [TrustedContact] = []

        let query = """
        SELECT
            contact_id,
            name,
            phone,
            contact_type,
            share_live_location,
            share_interest_profile,
            sos_message,
            shareable
        FROM trusted_contacts
        WHERE shareable = 'true'
        ORDER BY name COLLATE NOCASE ASC
        """
        var statement: OpaquePointer?

        guard sqlite3_prepare_v2(db, query, -1, &statement, nil) == SQLITE_OK else {
            print("DatabaseHelper: Error preparing contacts query")
            return contacts
        }

        while sqlite3_step(statement) == SQLITE_ROW {
            let id = String(cString: sqlite3_column_text(statement, 0))
            let name = sqlite3_column_text(statement, 1).flatMap { String(cString: $0) }
            let phone = sqlite3_column_text(statement, 2).flatMap { String(cString: $0) }
            let contactType = sqlite3_column_text(statement, 3).flatMap { String(cString: $0) }
            let shareLoc = String(cString: sqlite3_column_text(statement, 4)) == "true"
            let shareProfile = String(cString: sqlite3_column_text(statement, 5)) == "true"

            // ⭐ NEW: Fetch sosMessage field
            let sosMessage = sqlite3_column_text(statement, 6).flatMap { String(cString: $0) }

            // ⭐ NEW: Fetch shareable field
            let shareable = String(cString: sqlite3_column_text(statement, 7)) == "true"

            print("DatabaseHelper:   📋 Fetched contact: id=\(id), name=\(name ?? ""), sosMessage='\(sosMessage ?? "")', shareable=\(shareable)")

            if !id.isEmpty {
                contacts.append(TrustedContact(
                    id: id,
                    name: name,
                    phone: phone,
                    contactType: contactType ?? "sms",
                    shareLocation: shareLoc,
                    shareProfileDetails: shareProfile,
                    sosMessage: sosMessage,      // ⭐ NEW
                    shareable: shareable          // ⭐ NEW
                ))
            }
        }

        sqlite3_finalize(statement)
        print("DatabaseHelper: Loaded \(contacts.count) shareable trusted contacts")
        return contacts
    }

    // MARK: - Interest Profile

    func getInterestProfile(byId profileId: String) -> InterestProfile? {
        let query = """
        SELECT profile_id, name, email, phone, gender, image_url, address, social_links
        FROM interest_profiles
        WHERE profile_id = ?
        LIMIT 1
        """
        var statement: OpaquePointer?

        guard sqlite3_prepare_v2(db, query, -1, &statement, nil) == SQLITE_OK else {
            print("DatabaseHelper: Error preparing profile query")
            return nil
        }

        sqlite3_bind_text(statement, 1, (profileId as NSString).utf8String, -1, nil)

        var profile: InterestProfile?

        if sqlite3_step(statement) == SQLITE_ROW {
            let id = String(cString: sqlite3_column_text(statement, 0))
            let name = sqlite3_column_text(statement, 1).flatMap { String(cString: $0) }
            let email = sqlite3_column_text(statement, 2).flatMap { String(cString: $0) }
            let phone = sqlite3_column_text(statement, 3).flatMap { String(cString: $0) }
            let gender = sqlite3_column_text(statement, 4).flatMap { String(cString: $0) }
            let imageUrl = sqlite3_column_text(statement, 5).flatMap { String(cString: $0) }
            let address = sqlite3_column_text(statement, 6).flatMap { String(cString: $0) }
            let socialLinksJson = sqlite3_column_text(statement, 7).flatMap { String(cString: $0) }

            let socialLinks = parseSocialLinks(json: socialLinksJson)

            profile = InterestProfile(
                id: id,
                name: name,
                email: email,
                phone: phone,
                gender: gender,
                imageUrl: imageUrl,
                address: address,
                socialLinks: socialLinks
            )
        }

        sqlite3_finalize(statement)
        return profile
    }

    private func parseSocialLinks(json: String?) -> [SocialLink] {
        guard let json = json, !json.isEmpty else { return [] }

        guard let data = json.data(using: .utf8),
              let array = try? JSONSerialization.jsonObject(with: data) as? [[String: String]] else {
            return []
        }

        return array.compactMap { dict in
            guard let name = dict["name"], let link = dict["link"],
                  !name.isEmpty, !link.isEmpty else {
                return nil
            }
            return SocialLink(name: name, link: link)
        }
    }

    // MARK: - Insert SOS History

    // ✅ UPDATED: Removed 'message' parameter (now stored in sentToJson per contact)
    func insertSosHistory(
        userId: String,
        profileId: String,
        wakeWord: String,
        sentToJson: String,
        lat: Double,
        lng: Double,
        address: String?
    ) -> Bool {
        print("DatabaseHelper:   ══════════════════════════════════════")
        print("DatabaseHelper:   📝 insertSosHistory() CALLED")
        print("DatabaseHelper:      userId: '\(userId)'")
        print("DatabaseHelper:      profileId: '\(profileId)'")
        print("DatabaseHelper:      wakeWord: '\(wakeWord)'")
        print("DatabaseHelper:      lat: \(lat), lng: \(lng)")
        print("DatabaseHelper:      address: '\(address ?? "")'")
        print("DatabaseHelper:      sentToJson length: \(sentToJson.count) chars")
        print("DatabaseHelper:      sentToJson preview (first 300 chars):")
        print("DatabaseHelper:         \(String(sentToJson.prefix(300)))")

        let query = """
        INSERT INTO sos_history (
            sos_id, user_id, profile_id, wake_word, sent_to,
            location_lat, location_lng, location_address, delivered, is_synced,
            last_modified_at, sync_error
        ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
        """
        var statement: OpaquePointer?

        guard sqlite3_prepare_v2(db, query, -1, &statement, nil) == SQLITE_OK else {
            print("DatabaseHelper: Error preparing SOS insert")
            return false
        }

        let sosId = UUID().uuidString
        let timestamp = ISO8601DateFormatter().string(from: Date())

        sqlite3_bind_text(statement, 1, (sosId as NSString).utf8String, -1, nil)
        sqlite3_bind_text(statement, 2, (userId as NSString).utf8String, -1, nil)
        sqlite3_bind_text(statement, 3, (profileId as NSString).utf8String, -1, nil)
        sqlite3_bind_text(statement, 4, (wakeWord as NSString).utf8String, -1, nil)
        sqlite3_bind_text(statement, 5, (sentToJson as NSString).utf8String, -1, nil)
        sqlite3_bind_double(statement, 6, lat)
        sqlite3_bind_double(statement, 7, lng)
        sqlite3_bind_text(statement, 8, (address as NSString?)?.utf8String, -1, nil)
        sqlite3_bind_text(statement, 9, ("false" as NSString).utf8String, -1, nil)
        sqlite3_bind_text(statement, 10, ("false" as NSString).utf8String, -1, nil)
        sqlite3_bind_text(statement, 11, (timestamp as NSString).utf8String, -1, nil)
        sqlite3_bind_null(statement, 12)

        let result = sqlite3_step(statement) == SQLITE_DONE
        sqlite3_finalize(statement)

        print("DatabaseHelper:      ✅ SOS Insert: \(result ? "SUCCESS" : "FAILED")")
        print("DatabaseHelper:   ══════════════════════════════════════")
        return result
    }

    // MARK: - Insert Evidence

    func insertEvidence(
        userId: String,
        profileId: String,
        recordingPath: String,
        wakeWord: String
    ) -> Bool {
        let query = """
        INSERT INTO evidence (
            evidence_id, user_id, profile_id, recording_path, wake_word,
            wave_forms, is_synced, last_modified_at, sync_error
        ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
        """
        var statement: OpaquePointer?

        guard sqlite3_prepare_v2(db, query, -1, &statement, nil) == SQLITE_OK else {
            print("DatabaseHelper: Error preparing evidence insert")
            return false
        }

        let evidenceId = UUID().uuidString
        let timestamp = ISO8601DateFormatter().string(from: Date())

        sqlite3_bind_text(statement, 1, (evidenceId as NSString).utf8String, -1, nil)
        sqlite3_bind_text(statement, 2, (userId as NSString).utf8String, -1, nil)
        sqlite3_bind_text(statement, 3, (profileId as NSString).utf8String, -1, nil)
        sqlite3_bind_text(statement, 4, (recordingPath as NSString).utf8String, -1, nil)
        sqlite3_bind_text(statement, 5, (wakeWord as NSString).utf8String, -1, nil)
        sqlite3_bind_null(statement, 6)
        sqlite3_bind_text(statement, 7, ("false" as NSString).utf8String, -1, nil)
        sqlite3_bind_text(statement, 8, (timestamp as NSString).utf8String, -1, nil)
        sqlite3_bind_null(statement, 9)

        let result = sqlite3_step(statement) == SQLITE_DONE
        sqlite3_finalize(statement)

        print("DatabaseHelper: Evidence insert \(result ? "succeeded" : "failed")")
        return result
    }

    // MARK: - Update SOS Delivery Status

    func markSosAsDelivered(profileId: String, wakeWord: String) -> Bool {
        let query = """
        UPDATE sos_history
        SET delivered = 'true'
        WHERE profile_id = ? AND wake_word = ? AND delivered = 'false'
        """
        var statement: OpaquePointer?

        guard sqlite3_prepare_v2(db, query, -1, &statement, nil) == SQLITE_OK else {
            print("DatabaseHelper: Error preparing SOS update")
            return false
        }

        sqlite3_bind_text(statement, 1, (profileId as NSString).utf8String, -1, nil)
        sqlite3_bind_text(statement, 2, (wakeWord as NSString).utf8String, -1, nil)

        let result = sqlite3_step(statement) == SQLITE_DONE
        let changes = sqlite3_changes(db)

        sqlite3_finalize(statement)

        print("DatabaseHelper: Updated \(changes) SOS record(s) as delivered")
        return result
    }
}