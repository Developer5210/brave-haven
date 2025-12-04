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
        private const val TRANSCRIPTION_CHANNEL = "com.wakeword.detector/transcription"
        private const val AUDIO_CHANNEL = "com.wakeword.detector/audio"
        private const val PERMISSION_CHANNEL = "com.wakeword.detector/permissions"
        private const val MANUAL_SOS_CHANNEL = "com.mybravehaven.app/manual_sos"
        private const val TAG = "MainActivity"
        private const val PREFS = "wakeword_service"

        // Service status keys
        private const val K_RUNNING = "running"
        private const val K_TTL = "ttlMinutes"
        private const val K_PROFILE_ID = "profileId"
        private const val K_STARTED_AT = "startedAt"
        private const val K_ENDS_AT = "endsAt"

        private const val K_USER_ID = "userId"
        private const val K_USER_NAME = "userName"
        private const val K_USER_EMAIL = "userEmail"
        private const val K_USER_PHONE = "userPhone"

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
    private lateinit var fileTranscriptionHandler: FileTranscriptionHandler
    private lateinit var audioRecorder: AudioRecorder
    private lateinit var permissionManager: PermissionManager

    private var transcriptionMethodChannel: MethodChannel? = null
    private var audioMethodChannel: MethodChannel? = null
    private var permissionMethodChannel: MethodChannel? = null
    private var manualSosMethodChannel: MethodChannel? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // Initialize helpers
        voskHelper = VoskHelper(this, filesDir)
        fileTranscriptionHandler = FileTranscriptionHandler(this, voskHelper)
        audioRecorder = AudioRecorder(this, filesDir, voskHelper)
        permissionManager = PermissionManager(this, this)

        // Setup transcription method channel (only transcribeFile)
        transcriptionMethodChannel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            TRANSCRIPTION_CHANNEL
        )

        transcriptionMethodChannel?.setMethodCallHandler { call, result ->
            when (call.method) {
                "transcribeFile" -> {
                    val audioPath = call.argument<String>("audioPath")
                    if (audioPath == null) {
                        result.error("INVALID_PATH", "Audio path is required", null)
                    } else {
                        fileTranscriptionHandler.transcribeFile(audioPath, result)
                    }
                }

                else -> result.notImplemented()
            }
        }

        // Setup audio method channel (for wake word detection)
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

        manualSosMethodChannel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            MANUAL_SOS_CHANNEL
        )

        manualSosMethodChannel?.setMethodCallHandler { call, result ->
            handleManualSosMethodCall(call, result)
        }

        // Initialize Vosk model for wake word detection
        voskHelper.initModel { ready ->
            audioMethodChannel?.invokeMethod(
                if (ready) "onModelReady" else "onModelError",
                ready
            )
        }
    }

    private fun handleManualSosMethodCall(
        call: io.flutter.plugin.common.MethodCall,
        result: MethodChannel.Result
    ) {
        when (call.method) {
            "triggerManualSos" -> {
                try {
                    val sosHandler = SosHandler(
                        context = this,
                        userId = call.argument<String>("userId") ?: "",
                        userName = call.argument<String>("userName") ?: "",
                        userEmail = call.argument<String>("userEmail") ?: "",
                        userPhone = call.argument<String>("userPhone") ?: ""
                    )
                    sosHandler.handleSos(
                        wakeWord = "MANUAL_SOS",
                        profileId = "manual-sos"
                    )
                    result.success(
                        hashMapOf(
                            "success" to true,
                            "message" to "SOS triggered successfully"
                        )
                    )

                    Log.d(TAG, "✅ Manual SOS handler invoked successfully")
                } catch (e: Exception) {
                    Log.e(TAG, "❌ Manual SOS error", e)
                    result.error("SOS_ERROR", e.message, null)
                }
            }

            else -> result.notImplemented()
        }
    }

    private fun handleAudioMethodCall(
        call: io.flutter.plugin.common.MethodCall,
        result: MethodChannel.Result
    ) {
        when (call.method) {
            "isModelReady" -> result.success(!voskHelper.isModelLoading())

            "recordAndRecognize" -> audioRecorder.recordAndRecognize(result)

            "startListeningService" -> {
                startListeningService(
                    call.argument<Int>("ttlMinutes") ?: 15,
                    call.argument<String>("profileId") ?: "",
                    call.argument<String>("userId") ?: "",
                    call.argument<String>("userName") ?: "",
                    call.argument<String>("userEmail") ?: "",
                    call.argument<String>("userPhone") ?: "",
                    result
                )
            }

            "stopListeningService" -> stopListeningService(result)

            "getServiceStatus" -> getServiceStatus(result)

            "getRecordingStatus" -> getRecordingStatus(result)

            "stopAndSaveRecording" -> stopAndSaveRecording(result)

            else -> result.notImplemented()
        }
    }

    private fun handlePermissionMethodCall(
        call: io.flutter.plugin.common.MethodCall,
        result: MethodChannel.Result
    ) {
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

        if (!permissionManager.onRequestPermissionsResult(requestCode, permissions, grantResults)) {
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
        userId: String,
        userName: String,
        userEmail: String,
        userPhone: String,
        result: MethodChannel.Result
    ) {
        try {
            val intent = Intent(this, WakeWordListeningService::class.java)
                .putExtra("ttlMinutes", ttlMinutes)
                .putExtra("profileId", profileId)
                .putExtra("userId", userId)
                .putExtra("userName", userName)
                .putExtra("userEmail", userEmail)
                .putExtra("userPhone", userPhone)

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