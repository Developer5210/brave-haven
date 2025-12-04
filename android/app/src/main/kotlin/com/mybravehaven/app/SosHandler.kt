package com.mybravehaven.app

import android.content.Context
import android.location.Location
import android.location.LocationManager
import android.os.Build
import android.util.Log
import com.google.firebase.functions.FirebaseFunctions
import com.google.firebase.functions.HttpsCallableResult
import org.json.JSONArray
import org.json.JSONObject
import java.util.Locale
import kotlin.concurrent.thread

class SosHandler(
    private val context: Context,
    private val userId: String,
    private val userName: String,
    private val userEmail: String?,
    private val userPhone: String?
) {

    companion object {
        private const val TAG = "SosHandler"
    }

    data class RecipientMessage(
        val contact: BraveHavenDbHelper.TrustedContactRow,
        val messageBody: String
    )

    fun handleSos(wakeWord: String, profileId: String?) {
        Log.d(TAG, "════════════════════════════════════════════════════════")
        Log.d(TAG, "🚨 handleSos() CALLED")
        Log.d(TAG, "   wakeWord: '$wakeWord'")
        Log.d(TAG, "   profileId: '$profileId'")
        Log.d(TAG, "   userName: '$userName'")
        Log.d(TAG, "════════════════════════════════════════════════════════")

        thread {
            try {
                Log.d(TAG, "📋 Step 1: Initializing DB and fetching shareable trusted contacts...")
                val db = BraveHavenDbHelper(context)
                val contacts = db.getAllTrustedContacts()
                    .filter { (it.phone ?: "").isNotBlank() && it.shareable == "true" }

                Log.d(TAG, "📞 Total shareable contacts with phone numbers: ${contacts.size}")
                contacts.forEachIndexed { index, contact ->
                    Log.d(
                        TAG,
                        "   Contact[$index]: id=${contact.id}, name=${contact.name}, phone=${
                            maskPhone(contact.phone)
                        }, type=${contact.contactType}, shareable=${contact.shareable}, sosMessage='${contact.sosMessage}'"
                    )
                }

                if (contacts.isEmpty()) {
                    Log.w(
                        TAG,
                        "⚠️ SOS triggered but no shareable trusted contacts found - ABORTING"
                    )
                    return@thread
                }

                Log.d(TAG, "📍 Step 2: Getting location...")
                val location = getBestLastLocation()
                val lat = location?.latitude ?: 0.0
                val lng = location?.longitude ?: 0.0
                Log.d(TAG, "   Location: lat=$lat, lng=$lng (location object: ${location != null})")

                val address = if (location != null) getAddressFromLocation(lat, lng) else null
                Log.d(TAG, "   Address: '$address'")

                // 🆕 CHECK: Skip profile lookup if manual SOS
                val profileDetails = if (profileId == "manual-sos") {
                    Log.d(TAG, "   ⚠️ Manual SOS detected - skipping profile lookup (no DB record)")
                    null
                } else {
                    profileId?.let { db.getInterestProfileById(it) }
                }.also {
                    Log.d(TAG, "   Profile details loaded: ${it != null}")
                }

                Log.d(
                    TAG,
                    "📍 Step 3: Building individual messages for ${contacts.size} contacts..."
                )

                // Build messages and store them with contact info
                val recipientMessages = contacts.mapIndexed { index, contact ->
                    val includeLocation = contact.shareLocation == "true"
                    val includeProfile = contact.shareProfileDetails == "true"

                    // Use contact's individual SOS message or fallback
                    val sosMessage = contact.sosMessage?.takeIf { it.isNotBlank() }
                        ?: "Emergency assistance needed!"

                    Log.d(TAG, "   ═══════════════════════════════════════════")
                    Log.d(TAG, "   Building message for contact[$index]: ${contact.name}")
                    Log.d(TAG, "      recipientId: ${contact.id}")
                    Log.d(TAG, "      phone: ${maskPhone(contact.phone)}")
                    Log.d(TAG, "      includeLocation: $includeLocation")
                    Log.d(TAG, "      includeProfile: $includeProfile")
                    Log.d(TAG, "      ⭐ Individual sosMessage: '$sosMessage'")

                    val messageBody = buildSosMessage(
                        sosMessage = sosMessage,
                        wakeWord = wakeWord,
                        latitude = lat,
                        longitude = lng,
                        address = address,
                        includeLocation = includeLocation,
                        profileDetails = profileDetails,
                        includeProfile = includeProfile
                    )

                    Log.d(TAG, "      ✅ Message built. Length: ${messageBody.length} chars")
                    Log.d(TAG, "      📄 First 150 chars of message:")
                    Log.d(TAG, "         ${messageBody.take(150).replace("\n", "\\n")}")
                    Log.d(TAG, "   ═══════════════════════════════════════════")

                    RecipientMessage(contact, messageBody)
                }

                Log.d(TAG, "💾 Step 4: Storing local SOS history WITH individual messages...")
                storeLocalSosHistory(
                    db = db,
                    profileId = profileId ?: "",
                    wakeWord = wakeWord,
                    recipientMessages = recipientMessages,
                    lat = lat,
                    lng = lng,
                    address = address
                )

                Log.d(TAG, "📤 Step 5: Preparing Firebase Function payload...")
                val messages = recipientMessages.map { rm ->
                    hashMapOf(
                        "recipientId" to rm.contact.id,
                        "recipientName" to (rm.contact.name ?: ""),
                        "phone" to (rm.contact.phone ?: ""),
                        "contactType" to (rm.contact.contactType ?: "sms"),
                        "message" to rm.messageBody
                    )
                }

                Log.d(TAG, "🔥 Step 6: Sending SOS via Firebase Function...")
                Log.d(TAG, "   Total messages to send: ${messages.size}")
                sendSosViaFirebaseFunction(messages, profileId, wakeWord)

            } catch (e: Exception) {
                Log.e(TAG, "❌❌❌ EXCEPTION in handleSos()", e)
                Log.e(TAG, "   Exception type: ${e.javaClass.simpleName}")
                Log.e(TAG, "   Exception message: ${e.message}")
                e.printStackTrace()
            }
        }
    }

    private fun buildSosMessage(
        sosMessage: String,
        wakeWord: String,
        latitude: Double,
        longitude: Double,
        address: String?,
        includeLocation: Boolean,
        profileDetails: BraveHavenDbHelper.InterestProfileRow?,
        includeProfile: Boolean
    ): String {
        Log.d(TAG, "         → buildSosMessage() called")
        val sb = StringBuilder()
        sb.append("🚨 EMERGENCY ALERT 🚨\n\n")

        sb.append(userName).append(" needs help!\n\n")

        sb.append(sosMessage)
        sb.append("\n\nTriggered by: \"").append(wakeWord).append('"')

        val hasContactInfo = !userEmail.isNullOrBlank() || !userPhone.isNullOrBlank()
        if (hasContactInfo) {
            sb.append("\n\n👤 Contact:\n")
            if (!userEmail.isNullOrBlank()) {
                sb.append("📧 ").append(userEmail).append('\n')
            }
            if (!userPhone.isNullOrBlank()) {
                sb.append("📱 ").append(userPhone).append('\n')
            }
        }

        if (includeLocation && latitude != 0.0 && longitude != 0.0) {
            Log.d(TAG, "            Adding location to message")
            sb.append("\n\n📍 LOCATION:\n")
            sb.append("Coordinates: ").append(latitude).append(", ").append(longitude).append('\n')
            sb.append("Google Maps: https://www.google.com/maps?q=")
                .append(latitude).append(',').append(longitude)
            if (!address.isNullOrBlank()) {
                sb.append("\nAddress: ").append(address)
            }
        }

        // 🆕 IMPORTANT: Profile will be null for "manual-sos" profileId
        // This prevents trying to add non-existent profile data
        if (includeProfile && profileDetails != null) {
            Log.d(TAG, "            Adding profile details to message")
            sb.append("\n\n👤 PROFILE DETAILS:\n")
            profileDetails.name?.takeIf { it.isNotBlank() }?.let {
                sb.append("Name: ").append(it).append('\n')
            }
            profileDetails.gender?.takeIf { it.isNotBlank() }?.let {
                sb.append("Gender: ").append(it).append('\n')
            }
            profileDetails.phone?.takeIf { it.isNotBlank() }?.let {
                sb.append("Phone: ").append(it).append('\n')
            }
            profileDetails.email?.takeIf { it.isNotBlank() }?.let {
                sb.append("Email: ").append(it).append('\n')
            }
            profileDetails.address?.takeIf { it.isNotBlank() }?.let {
                sb.append("Address: ").append(it).append('\n')
            }
            if (profileDetails.socialLinks.isNotEmpty()) {
                sb.append("Social links:\n")
                profileDetails.socialLinks.forEach { link ->
                    val n = link.name ?: "Link"
                    val l = link.link ?: ""
                    if (l.isNotBlank()) {
                        sb.append("• ").append(n).append(": ").append(l).append('\n')
                    }
                }
            }
            profileDetails.imageUrl?.takeIf { it.isNotBlank() }?.let {
                sb.append("Image: ").append(it).append('\n')
            }
            if (sb.lastOrNull() == '\n') {
                sb.deleteCharAt(sb.length - 1)
            }
        } else if (includeProfile && profileDetails == null) {
            // Profile was requested but not found (e.g., manual-sos)
            Log.d(
                TAG,
                "            Profile details requested but not available (likely manual SOS)"
            )
        }

        return sb.toString()
    }

    private fun storeLocalSosHistory(
        db: BraveHavenDbHelper,
        profileId: String,
        wakeWord: String,
        recipientMessages: List<RecipientMessage>,
        lat: Double,
        lng: Double,
        address: String?
    ) {
        Log.d(TAG, "   → storeLocalSosHistory() called")
        Log.d(TAG, "      profileId: '$profileId'")
        Log.d(TAG, "      wakeWord: '$wakeWord'")
        Log.d(TAG, "      recipients count: ${recipientMessages.size}")

        val recipients = JSONArray().apply {
            recipientMessages.forEachIndexed { index, rm ->
                Log.d(TAG, "      ┌─────────────────────────────────────────")
                Log.d(TAG, "      Building JSON for recipient[$index]:")
                Log.d(TAG, "         id: ${rm.contact.id}")
                Log.d(TAG, "         name: ${rm.contact.name}")
                Log.d(TAG, "         phone: ${maskPhone(rm.contact.phone)}")
                Log.d(TAG, "         contactType: ${rm.contact.contactType}")
                Log.d(TAG, "         message length: ${rm.messageBody.length}")
                Log.d(
                    TAG,
                    "         message preview: ${rm.messageBody.take(100).replace("\n", "\\n")}"
                )

                put(JSONObject().apply {
                    put("id", rm.contact.id)
                    put("name", rm.contact.name ?: "")
                    put("phone", rm.contact.phone ?: "")
                    put("contactType", rm.contact.contactType ?: "sms")
                    put("message", rm.messageBody) // ⭐ STORING INDIVIDUAL MESSAGE HERE
                })
                Log.d(TAG, "      └─────────────────────────────────────────")
            }
        }

        Log.d(TAG, "      📦 Full Recipients JSON (first 500 chars):")
        Log.d(TAG, "         ${recipients.toString().take(500)}")

        val success = db.insertSosHistoryRow(
            userId = userId, // 🆕 Use actual userId
            profileId = profileId,
            wakeWord = wakeWord,
            sentToJson = recipients.toString(),
            lat = lat,
            lng = lng,
            address = address
        )

        Log.d(TAG, "      Local SOS stored: ${if (success) "✅ SUCCESS" else "❌ FAILED"}")
    }

    private fun sendSosViaFirebaseFunction(
        messages: List<HashMap<String, String>>,
        profileId: String?,
        wakeWord: String
    ) {
        Log.d(TAG, "   ════════════════════════════════════════")
        Log.d(TAG, "   🔥 sendSosViaFirebaseFunction() STARTED")
        Log.d(TAG, "   ════════════════════════════════════════")

        try {
            Log.d(TAG, "      Initializing Firebase Functions (region: us-central1)...")
            val functions = FirebaseFunctions.getInstance("us-central1")
            Log.d(TAG, "      ✅ Firebase Functions instance created")

            val summary = messages.joinToString { m ->
                val phone = maskPhone(m["phone"])
                val type = m["contactType"] ?: "sms"
                "$phone:$type"
            }
            Log.d(TAG, "      Messages summary: $summary")
            Log.d(TAG, "      Total messages: ${messages.size}")

            messages.forEachIndexed { index, msg ->
                Log.d(TAG, "      Message[$index]:")
                Log.d(TAG, "         recipientId: ${msg["recipientId"]}")
                Log.d(TAG, "         recipientName: ${msg["recipientName"]}")
                Log.d(TAG, "         phone: ${maskPhone(msg["phone"])}")
                Log.d(TAG, "         contactType: ${msg["contactType"]}")
                Log.d(TAG, "         message length: ${msg["message"]?.length ?: 0}")
            }

            val data = hashMapOf("messages" to messages)
            Log.d(TAG, "      Data payload prepared. Keys: ${data.keys}")

            Log.d(TAG, "      🚀 Calling Firebase Function 'sendSosAlert'...")

            functions
                .getHttpsCallable("sendSosAlert")
                .call(data)
                .addOnSuccessListener { result: HttpsCallableResult ->
                    Log.d(TAG, "      ✅✅✅ Firebase Function SUCCESS CALLBACK")
                    handleFunctionSuccess(result, profileId, wakeWord)
                }
                .addOnFailureListener { e ->
                    Log.e(TAG, "      ❌❌❌ Firebase Function FAILURE CALLBACK")
                    Log.e(TAG, "      Exception type: ${e.javaClass.simpleName}")
                    Log.e(TAG, "      Exception message: ${e.message}")
                    e.printStackTrace()
                }

            Log.d(TAG, "      Firebase Function call initiated (async)")

        } catch (e: Exception) {
            Log.e(TAG, "      ❌❌❌ EXCEPTION in sendSosViaFirebaseFunction()")
            Log.e(TAG, "      Exception type: ${e.javaClass.simpleName}")
            Log.e(TAG, "      Exception message: ${e.message}")
            e.printStackTrace()
        }

        Log.d(TAG, "   ════════════════════════════════════════")
        Log.d(TAG, "   🔥 sendSosViaFirebaseFunction() ENDED")
        Log.d(TAG, "   ════════════════════════════════════════")
    }

    private fun handleFunctionSuccess(
        result: HttpsCallableResult,
        profileId: String?,
        wakeWord: String
    ) {
        Log.d(TAG, "         ▶▶▶ handleFunctionSuccess() CALLED")
        Log.d(TAG, "         Raw result data type: ${result.data?.javaClass?.simpleName}")
        Log.d(TAG, "         Raw result data: ${result.data}")

        val response = result.data as? Map<*, *>
        Log.d(TAG, "         Response map keys: ${response?.keys}")

        val totalSent = (response?.get("totalSent") as? Number)?.toInt() ?: 0
        val totalFailed = (response?.get("totalFailed") as? Number)?.toInt() ?: 0

        Log.d(TAG, "         ✉️ Function result: totalSent=$totalSent, totalFailed=$totalFailed")

        val results = response?.get("results") as? List<*>
        Log.d(TAG, "         Results array size: ${results?.size ?: 0}")

        results?.forEachIndexed { idx, rAny ->
            Log.d(TAG, "         ┌────────────────────────────────")
            Log.d(TAG, "         Result[$idx]:")
            val r = rAny as? Map<*, *>
            if (r == null) {
                Log.d(TAG, "            ⚠️ Result is null or not a map")
                return@forEachIndexed
            }

            val phone = r["phone"] as? String
            val sms = r["sms"] as? Map<*, *>
            val wa = r["whatsapp"] as? Map<*, *>

            Log.d(TAG, "            phone: ${maskPhone(phone)}")
            logChannelResult("SMS", sms)
            logChannelResult("WhatsApp", wa)
        }
        Log.d(TAG, "         └────────────────────────────────")

        if (totalSent > 0) {
            Log.d(TAG, "         ✅✅✅ SOS successfully sent to $totalSent contact(s)")
            updateLocalSosAsDelivered(profileId ?: "", wakeWord)
        } else {
            Log.w(TAG, "         ⚠️⚠️⚠️ ALL SOS sends FAILED. Failed count: $totalFailed")
        }

        Log.d(TAG, "         ▶▶▶ handleFunctionSuccess() COMPLETED")
    }

    private fun logChannelResult(label: String, result: Map<*, *>?) {
        if (result == null) {
            Log.d(TAG, "               $label: null")
            return
        }

        val success = result["success"]
        val sid = result["sid"]
        val status = result["status"]
        val error = result["error"]

        Log.d(TAG, "               $label:")
        Log.d(TAG, "                  success: $success")
        Log.d(TAG, "                  sid: $sid")
        Log.d(TAG, "                  status: $status")
        Log.d(TAG, "                  error: $error")
    }

    private fun updateLocalSosAsDelivered(profileId: String, wakeWord: String) {
        Log.d(TAG, "            → updateLocalSosAsDelivered() called")
        Log.d(TAG, "               profileId: '$profileId'")
        Log.d(TAG, "               wakeWord: '$wakeWord'")

        try {
            val db = BraveHavenDbHelper(context).writableDatabase
            val values = android.content.ContentValues().apply {
                put("delivered", "true")
            }

            val updated = db.update(
                "sos_history",
                values,
                "profile_id = ? AND wake_word = ? AND delivered = 'false'",
                arrayOf(profileId, wakeWord)
            )

            if (updated > 0) {
                Log.d(TAG, "               ✅ Marked $updated SOS record(s) as delivered")
            } else {
                Log.w(TAG, "               ⚠️ No records were updated (updated count: 0)")
            }
        } catch (e: Exception) {
            Log.e(TAG, "               ❌ Failed to update SOS delivery status")
            Log.e(TAG, "               Exception: ${e.message}")
            e.printStackTrace()
        }
    }

    private fun getBestLastLocation(): Location? {
        Log.d(TAG, "   → getBestLastLocation() called")
        return try {
            val lm = context.getSystemService(Context.LOCATION_SERVICE) as LocationManager
            val providers = listOf(
                LocationManager.GPS_PROVIDER,
                LocationManager.NETWORK_PROVIDER
            )

            Log.d(TAG, "      Available providers: $providers")

            var best: Location? = null
            for (provider in providers) {
                val location = try {
                    lm.getLastKnownLocation(provider)
                } catch (e: SecurityException) {
                    Log.w(TAG, "      SecurityException for provider: $provider")
                    null
                }

                if (location != null) {
                    Log.d(
                        TAG,
                        "      Provider '$provider': lat=${location.latitude}, lng=${location.longitude}, time=${location.time}"
                    )
                    if (best == null || location.time > best.time) {
                        best = location
                        Log.d(TAG, "         ↑ This is now the BEST location")
                    }
                } else {
                    Log.d(TAG, "      Provider '$provider': no location available")
                }
            }

            Log.d(
                TAG,
                "      Final best location: ${if (best != null) "lat=${best.latitude}, lng=${best.longitude}" else "null"}"
            )
            best
        } catch (e: Exception) {
            Log.e(TAG, "      ❌ Exception in getBestLastLocation(): ${e.message}")
            e.printStackTrace()
            null
        }
    }

    private fun getAddressFromLocation(lat: Double, lng: Double): String? {
        Log.d(TAG, "   → getAddressFromLocation() called for lat=$lat, lng=$lng")
        return try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                Log.d(TAG, "      Android version >= TIRAMISU, returning null")
                null
            } else {
                @Suppress("DEPRECATION")
                val geocoder = android.location.Geocoder(context, Locale.getDefault())
                Log.d(TAG, "      Geocoder created, calling getFromLocation()...")

                @Suppress("DEPRECATION")
                val addresses = geocoder.getFromLocation(lat, lng, 1)

                if (!addresses.isNullOrEmpty()) {
                    val address = addresses[0]
                    Log.d(TAG, "      Address found: ${address.getAddressLine(0)}")
                    buildString {
                        if (address.featureName != null) append(address.featureName).append(", ")
                        if (address.thoroughfare != null) append(address.thoroughfare).append(", ")
                        if (address.locality != null) append(address.locality).append(", ")
                        if (address.adminArea != null) append(address.adminArea).append(", ")
                        if (address.countryName != null) append(address.countryName)
                    }.trim().trimEnd(',')
                } else {
                    Log.d(TAG, "      No addresses found")
                    null
                }
            }
        } catch (e: Exception) {
            Log.e(TAG, "      ❌ Geocoder error: ${e.message}")
            e.printStackTrace()
            null
        }
    }

    private fun maskPhone(phone: String?): String {
        if (phone.isNullOrBlank()) return "∅"
        return if (phone.length > 6) {
            phone.take(phone.length - 6) + "••••••"
        } else {
            phone
        }
    }
}