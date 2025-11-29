package com.mybravehaven.app

import android.app.Activity
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Bundle
import android.os.ResultReceiver
import android.util.Log
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    companion object {
        private const val AUDIO_CHANNEL = "com.wakeword.detector/audio"
        private const val PERMISSION_CHANNEL = "com.wakeword.detector/permissions"
        private const val TAG = "MainActivity"
        private const val PREFS = "wakeword_service"

        // Service status keys
        private const val K_RUNNING = "running"
        private const val K_TTL = "ttlMinutes"
        private const val K_PROFILE_ID = "profileId"
        private const val K_STARTED_AT = "startedAt"
        private const val K_ENDS_AT = "endsAt"

        // Recording status keys
        private const val K_REC_ACTIVE = "rec_active"
        private const val K_REC_STARTED_AT = "rec_started_at"
        private const val K_REC_FILE = "rec_file"
        private const val K_REC_PROFILE_ID = "rec_profile_id"
        private const val K_REC_WAKE_WORD = "rec_wake_word"
        private const val K_REC_CATEGORY = "rec_category"

        private const val ACTION_STOP_AND_SAVE = "com.mybravehaven.app.ACTION_STOP_AND_SAVE"
        private const val EXTRA_RESULT_RECEIVER = "resultReceiver"
    }

    private lateinit var voskHelper: VoskHelper
    private lateinit var audioRecorder: AudioRecorder
    private lateinit var permissionManager: PermissionManager

    private var audioMethodChannel: MethodChannel? = null
    private var permissionMethodChannel: MethodChannel? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // Initialize helpers
        voskHelper = VoskHelper(this, filesDir)
        audioRecorder = AudioRecorder(this, filesDir, voskHelper)
        permissionManager = PermissionManager(this, this)

        // Setup audio method channel
        audioMethodChannel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            AUDIO_CHANNEL
        )

        audioMethodChannel?.setMethodCallHandler { call, result ->
            handleAudioMethodCall(call, result)
        }

        // Setup permission method channel
        permissionMethodChannel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            PERMISSION_CHANNEL
        )

        permissionMethodChannel?.setMethodCallHandler { call, result ->
            handlePermissionMethodCall(call, result)
        }

        // Initialize Vosk model
        voskHelper.initModel { ready ->
            audioMethodChannel?.invokeMethod(
                if (ready) "onModelReady" else "onModelError",
                ready
            )
        }
    }

    private fun handleAudioMethodCall(call: io.flutter.plugin.common.MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "isModelReady" -> result.success(!voskHelper.isModelLoading())

            "recordAndRecognize" -> audioRecorder.recordAndRecognize(result)

            "startListeningService" -> {
                val ttlMinutes = call.argument<Int>("ttlMinutes") ?: 15
                val profileId = call.argument<String>("profileId") ?: ""
                val message = call.argument<String>("message") ?: ""
                startListeningService(ttlMinutes, profileId, message, result)
            }

            "stopListeningService" -> stopListeningService(result)

            "getServiceStatus" -> getServiceStatus(result)

            "getRecordingStatus" -> getRecordingStatus(result)

            "stopAndSaveRecording" -> stopAndSaveRecording(result)

            else -> result.notImplemented()
        }
    }

    private fun handlePermissionMethodCall(call: io.flutter.plugin.common.MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "checkMicrophonePermission" -> {
                result.success(permissionManager.checkMicrophonePermission())
            }

            "requestMicrophonePermission" -> {
                permissionManager.requestMicrophonePermission(result)
            }

            "checkSpeechPermission" -> {
                result.success(permissionManager.checkSpeechPermission())
            }

            "requestSpeechPermission" -> {
                permissionManager.requestSpeechPermission(result)
            }

            "checkLocationWhenInUsePermission" -> {
                result.success(permissionManager.checkLocationWhenInUsePermission())
            }

            "requestLocationWhenInUsePermission" -> {
                permissionManager.requestLocationWhenInUsePermission(result)
            }

            "checkLocationAlwaysPermission" -> {
                result.success(permissionManager.checkLocationAlwaysPermission())
            }

            "requestLocationAlwaysPermission" -> {
                permissionManager.requestLocationAlwaysPermission(result)
            }

            "checkContactsPermission" -> {
                result.success(permissionManager.checkContactsPermission())
            }

            "requestContactsPermission" -> {
                permissionManager.requestContactsPermission(result)
            }

            "checkAllPermissions" -> {
                result.success(permissionManager.checkAllPermissions())
            }

            "openAppSettings" -> {
                permissionManager.openAppSettings()
                result.success(null)
            }

            else -> result.notImplemented()
        }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)

        // Let permission manager handle the result
        if (!permissionManager.onRequestPermissionsResult(requestCode, permissions, grantResults)) {
            // If permission manager didn't handle it, pass to parent
            Log.d(TAG, "Permission result not handled by manager")
        }
    }

    private fun getServiceStatus(result: MethodChannel.Result) {
        try {
            val prefs = getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            val running = WakeWordListeningService.isRunning
            val ttl = prefs.getInt(K_TTL, 0)
            val startedAt = prefs.getLong(K_STARTED_AT, 0L)
            val endsAt = prefs.getLong(K_ENDS_AT, 0L)
            val profileId = prefs.getString(K_PROFILE_ID, "") ?: ""

            var profileName: String? = null
            if (profileId.isNotBlank()) {
                val db = BraveHavenDbHelper(this)
                profileName = db.getInterestProfileById(profileId)?.name
            }

            val now = System.currentTimeMillis()
            val remainingMinutes = if (endsAt > now) ((endsAt - now) / 60_000L).toInt() else 0

            result.success(
                hashMapOf(
                    "running" to running,
                    "ttlMinutes" to ttl,
                    "startedAt" to startedAt,
                    "endsAt" to endsAt,
                    "remainingMinutes" to remainingMinutes,
                    "profileId" to profileId,
                    "profileName" to (profileName ?: "")
                )
            )
        } catch (e: Exception) {
            result.error("STATUS_ERROR", e.message, null)
        }
    }

    private fun getRecordingStatus(result: MethodChannel.Result) {
        val prefs = getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val active = prefs.getBoolean(K_REC_ACTIVE, false)
        val startedAt = prefs.getLong(K_REC_STARTED_AT, 0L)
        val file = prefs.getString(K_REC_FILE, "") ?: ""
        val profileId = prefs.getString(K_REC_PROFILE_ID, "") ?: ""
        val wakeWord = prefs.getString(K_REC_WAKE_WORD, "") ?: ""
        val category = prefs.getString(K_REC_CATEGORY, "") ?: ""
        val elapsed = if (active && startedAt > 0)
            (System.currentTimeMillis() - startedAt) else 0L

        result.success(
            hashMapOf(
                "active" to active,
                "startedAt" to startedAt,
                "elapsedMs" to elapsed,
                "filePath" to file,
                "profileId" to profileId,
                "wakeWord" to wakeWord,
                "category" to category
            )
        )
    }

    private fun stopAndSaveRecording(result: MethodChannel.Result) {
        val resultReceiver = object : ResultReceiver(null) {
            override fun onReceiveResult(resultCode: Int, resultData: Bundle?) {
                runOnUiThread {
                    if (resultCode == Activity.RESULT_OK && resultData != null) {
                        val map = hashMapOf(
                            "filePath" to (resultData.getString("filePath") ?: ""),
                            "durationMs" to resultData.getLong("durationMs", 0L),
                            "profileId" to (resultData.getString("profileId") ?: ""),
                            "wakeWord" to (resultData.getString("wakeWord") ?: ""),
                            "category" to (resultData.getString("category") ?: "")
                        )
                        result.success(map)
                    } else {
                        result.error("STOP_FAILED", "No active recording", null)
                    }
                }
            }
        }

        val intent = Intent(this, WakeWordListeningService::class.java)
            .setAction(ACTION_STOP_AND_SAVE)
            .putExtra(EXTRA_RESULT_RECEIVER, resultReceiver)

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            startForegroundService(intent)
        } else {
            startService(intent)
        }
    }

    private fun startListeningService(
        ttlMinutes: Int,
        profileId: String,
        message: String,
        result: MethodChannel.Result
    ) {
        try {
            val intent = Intent(this, WakeWordListeningService::class.java)
                .putExtra("ttlMinutes", ttlMinutes)
                .putExtra("profileId", profileId)
                .putExtra("message", message)

            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                startForegroundService(intent)
            } else {
                startService(intent)
            }
            result.success(null)
        } catch (e: Exception) {
            Log.e(TAG, "Service start error", e)
            result.error("SERVICE_ERROR", e.message, null)
        }
    }

    private fun stopListeningService(result: MethodChannel.Result) {
        try {
            stopService(Intent(this, WakeWordListeningService::class.java))
            result.success(null)
        } catch (e: Exception) {
            Log.e(TAG, "Service stop error", e)
            result.error("SERVICE_ERROR", e.message, null)
        }
    }
}