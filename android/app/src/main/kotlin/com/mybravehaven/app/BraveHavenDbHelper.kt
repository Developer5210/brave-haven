package com.mybravehaven.app

import android.content.ContentValues
import android.content.Context
import android.database.Cursor
import android.database.sqlite.SQLiteDatabase
import android.database.sqlite.SQLiteOpenHelper
import android.util.Log
import org.json.JSONArray
import java.time.LocalDateTime
import java.time.format.DateTimeFormatter
import java.time.format.DateTimeFormatterBuilder
import java.time.temporal.ChronoField
import java.util.UUID

/**
 * Read-only database helper with SOS insert capability.
 * Flutter owns the schema and mutations.
 */
class BraveHavenDbHelper(context: Context) :
    SQLiteOpenHelper(context, "brave_haven.db", null, 1) {

    companion object {
        private const val TAG = "BraveHavenDbHelper"
    }

    override fun onCreate(db: SQLiteDatabase) {
        // NO-OP: Flutter manages schema
    }

    override fun onUpgrade(db: SQLiteDatabase, oldVersion: Int, newVersion: Int) {
        // NO-OP: Flutter manages migrations
    }

    data class WakeWordRow(
        val text: String,
        val category: String,
        val audioPath: String
    )

    data class TrustedContactRow(
        val id: String,
        val name: String?,
        val phone: String?,
        val contactType: String?,
        val shareLocation: String?,
        val shareProfileDetails: String?,
        val sosMessage: String?,
        val shareable: String?
    )

    data class SocialLink(
        val name: String?,
        val link: String?
    )

    data class InterestProfileRow(
        val id: String,
        val name: String?,
        val email: String?,
        val phone: String?,
        val gender: String?,
        val imageUrl: String?,
        val address: String?,
        val socialLinks: List<SocialLink>
    )

    fun getAllWakeWords(): List<WakeWordRow> {
        val result = ArrayList<WakeWordRow>()
        var cursor: Cursor? = null

        try {
            cursor = readableDatabase.rawQuery(
                "SELECT text, category, audio_path FROM wake_words ORDER BY last_modified_at DESC",
                null
            )

            val idxText = cursor.getColumnIndex("text")
            val idxCategory = cursor.getColumnIndex("category")
            val idxPath = cursor.getColumnIndex("audio_path")

            while (cursor.moveToNext()) {
                val text = if (idxText >= 0) cursor.getString(idxText) ?: "" else ""
                val category = if (idxCategory >= 0) cursor.getString(idxCategory) ?: "" else ""
                val path = if (idxPath >= 0) cursor.getString(idxPath) ?: "" else ""

                if (text.isNotBlank()) {
                    result.add(WakeWordRow(text, category, path))
                }
            }
        } catch (e: Exception) {
            Log.e(TAG, "Error fetching wake words", e)
        } finally {
            cursor?.close()
        }

        return result
    }

    fun getAllTrustedContacts(): List<TrustedContactRow> {
        val result = ArrayList<TrustedContactRow>()
        var cursor: Cursor? = null

        try {
            cursor = readableDatabase.rawQuery(
                """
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
                """,
                null
            )

            val idxId = cursor.getColumnIndex("contact_id")
            val idxName = cursor.getColumnIndex("name")
            val idxPhone = cursor.getColumnIndex("phone")
            val idxType = cursor.getColumnIndex("contact_type")
            val idxShareLoc = cursor.getColumnIndex("share_live_location")
            val idxShareProfile = cursor.getColumnIndex("share_interest_profile")
            val idxSosMessage = cursor.getColumnIndex("sos_message")
            val idxShareable = cursor.getColumnIndex("shareable")

            while (cursor.moveToNext()) {
                val id = if (idxId >= 0) cursor.getString(idxId) ?: "" else ""
                val name = if (idxName >= 0) cursor.getString(idxName) else null
                val phone = if (idxPhone >= 0) cursor.getString(idxPhone) else null
                val type = if (idxType >= 0) cursor.getString(idxType) else "sms"
                val shareLoc = if (idxShareLoc >= 0) cursor.getString(idxShareLoc) else "false"
                val shareProf =
                    if (idxShareProfile >= 0) cursor.getString(idxShareProfile) else "false"
                val sosMessage = if (idxSosMessage >= 0) cursor.getString(idxSosMessage) else null
                val shareable = if (idxShareable >= 0) cursor.getString(idxShareable) else "false"

                Log.d(TAG, "   📋 Fetched contact: id=$id, name=$name, sosMessage='$sosMessage'")

                if (id.isNotBlank()) {
                    result.add(
                        TrustedContactRow(
                            id,
                            name,
                            phone,
                            type,
                            shareLoc,
                            shareProf,
                            sosMessage,
                            shareable
                        )
                    )
                }
            }
        } catch (e: Exception) {
            Log.e(TAG, "Error fetching trusted contacts", e)
        } finally {
            cursor?.close()
        }

        return result
    }

    fun getInterestProfileById(profileId: String): InterestProfileRow? {
        var cursor: Cursor? = null

        return try {
            cursor = readableDatabase.rawQuery(
                """
                SELECT profile_id, name, email, phone, gender, image_url, address, social_links
                FROM interest_profiles
                WHERE profile_id = ?
                LIMIT 1
                """.trimIndent(),
                arrayOf(profileId)
            )

            if (cursor.moveToFirst()) {
                val id = cursor.getString(cursor.getColumnIndexOrThrow("profile_id")) ?: ""
                if (id.isBlank()) return null

                InterestProfileRow(
                    id = id,
                    name = cursor.getString(cursor.getColumnIndexOrThrow("name")),
                    email = cursor.getString(cursor.getColumnIndexOrThrow("email")),
                    phone = cursor.getString(cursor.getColumnIndexOrThrow("phone")),
                    gender = cursor.getString(cursor.getColumnIndexOrThrow("gender")),
                    imageUrl = cursor.getString(cursor.getColumnIndexOrThrow("image_url")),
                    address = cursor.getString(cursor.getColumnIndexOrThrow("address")),
                    socialLinks = parseSocialLinks(
                        cursor.getString(cursor.getColumnIndexOrThrow("social_links"))
                    )
                )
            } else {
                null
            }
        } catch (e: Exception) {
            Log.e(TAG, "Error fetching interest profile", e)
            null
        } finally {
            cursor?.close()
        }
    }

    private fun parseSocialLinks(json: String?): List<SocialLink> {
        if (json.isNullOrBlank()) return emptyList()

        return try {
            val array = JSONArray(json)
            buildList {
                for (i in 0 until array.length()) {
                    val obj = array.optJSONObject(i) ?: continue
                    val name = obj.optString("name").takeIf { it.isNotBlank() }
                    val link = obj.optString("link").takeIf { it.isNotBlank() }
                    if (name != null && link != null) {
                        add(SocialLink(name, link))
                    }
                }
            }
        } catch (e: Exception) {
            Log.e(TAG, "Error parsing social links", e)
            emptyList()
        }
    }

    /**
     * Insert SOS history WITHOUT individual message parameter.
     * Each recipient's message is now stored in sentToJson.
     */
    fun insertSosHistoryRow(
        userId: String,
        profileId: String,
        wakeWord: String,
        sentToJson: String,
        lat: Double,
        lng: Double,
        address: String?
    ): Boolean {
        return try {
            Log.d(TAG, "   ═══════════════════════════════════════════")
            Log.d(TAG, "   📝 insertSosHistoryRow() CALLED")
            Log.d(TAG, "      userId: '$userId'")
            Log.d(TAG, "      profileId: '$profileId'")
            Log.d(TAG, "      wakeWord: '$wakeWord'")
            Log.d(TAG, "      lat: $lat, lng: $lng")
            Log.d(TAG, "      address: '$address'")
            Log.d(TAG, "      sentToJson length: ${sentToJson.length} chars")
            Log.d(TAG, "      sentToJson preview (first 300 chars):")
            Log.d(TAG, "         ${sentToJson.take(300)}")

            // Build local-time ISO8601 string with up to 6 fractional digits (no 'Z')
            val now = LocalDateTime.now()
            val microTruncated = now.withNano((now.nano / 1000) * 1000)
            val isoLocalUpToMicros: DateTimeFormatter = DateTimeFormatterBuilder()
                .append(DateTimeFormatter.ISO_LOCAL_DATE)
                .appendLiteral('T')
                .appendValue(ChronoField.HOUR_OF_DAY, 2)
                .appendLiteral(':')
                .appendValue(ChronoField.MINUTE_OF_HOUR, 2)
                .appendLiteral(':')
                .appendValue(ChronoField.SECOND_OF_MINUTE, 2)
                .appendFraction(ChronoField.NANO_OF_SECOND, 0, 6, true)
                .toFormatter()
            val lastModifiedAt = microTruncated.format(isoLocalUpToMicros)

            val values = ContentValues().apply {
                put("sos_id", UUID.randomUUID().toString())
                put("user_id", userId)
                put("profile_id", profileId)
                put("wake_word", wakeWord)
                put("sent_to", sentToJson) // ⭐ Contains array of recipients with their messages
                put("location_lat", lat)
                put("location_lng", lng)
                put("location_address", address)
                put("delivered", "false")
                put("is_synced", "false")
                put("last_modified_at", lastModifiedAt)
                put("sync_error", null as String?)
            }

            val rowId = writableDatabase.insert("sos_history", null, values)
            Log.d(TAG, "      ✅ SOS Insert: rowId=$rowId")
            Log.d(TAG, "   ═══════════════════════════════════════════")

            rowId != -1L
        } catch (e: Exception) {
            Log.e(TAG, "      ❌ SOS Insert failed", e)
            Log.e(TAG, "      Exception: ${e.message}")
            Log.d(TAG, "   ═══════════════════════════════════════════")
            e.printStackTrace()
            false
        }
    }
}