package com.mybravehaven.app

import android.app.Activity
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.Service
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.os.ResultReceiver
import android.util.Log
import androidx.core.app.NotificationCompat
import java.io.File
import java.util.concurrent.CountDownLatch

class WakeWordListeningService : Service() {

    companion object {
        private const val TAG = "WakeWordService"
        private const val CHANNEL_ID = "WakeWordServiceChannel"
        private const val ALERT_CHANNEL_ID = "WakeWordAlertChannel"
        private const val NOTIFICATION_ID = 1

        const val ACTION_STOP_AND_SAVE = "com.mybravehaven.app.ACTION_STOP_AND_SAVE"
        const val EXTRA_RESULT_RECEIVER = "resultReceiver"

        private const val PREFS = "wakeword_service"
        private const val K_RUNNING = "running"
        private const val K_TTL = "ttlMinutes"
        private const val K_PROFILE_ID = "profileId"
        private const val K_STARTED_AT = "startedAt"
        private const val K_ENDS_AT = "endsAt"

        // 🆕 User data keys
        private const val K_USER_ID = "userId"
        private const val K_USER_NAME = "userName"
        private const val K_USER_EMAIL = "userEmail"
        private const val K_USER_PHONE = "userPhone"

        var isRunning = false
    }

    private lateinit var wakeWordDetector: WakeWordDetector
    private lateinit var evidenceRecorder: EvidenceRecorder
    private lateinit var sosHandler: SosHandler

    private var stopHandler: Handler? = null
    private var stopRunnable: Runnable? = null
    private var selectedProfileId: String? = null
    private var currentTtlMinutes: Int = 15

    // 🆕 User data fields
    private var userId: String? = null
    private var userName: String? = null
    private var userEmail: String? = null
    private var userPhone: String? = null

    override fun onCreate() {
        super.onCreate()
        createNotificationChannels()
        isRunning = true

        Log.d(TAG, "🚀 Service onCreate")

        // Repair any corrupted WAV files from previous crashes
        WavHeaderRepairer.repairWavHeadersInDirectory(File(filesDir, "evidence"))

        evidenceRecorder = EvidenceRecorder(this, filesDir, PREFS, null)
        wakeWordDetector = WakeWordDetector(this, filesDir, evidenceRecorder)

        // 🆕 Don't initialize SosHandler here, wait for user data in onStartCommand

        // CRITICAL: Set up wake word listener
        wakeWordDetector.setOnWakeWordDetectedListener { wakeWord, category ->
            Log.d(TAG, "🔔 Wake word listener CALLED: wakeWord='$wakeWord', category='$category'")
            handleWakeWordDetection(wakeWord, category)
        }

        wakeWordDetector.setOnModelReadyListener {
            Log.d(TAG, "🎯 Model ready - starting listening")
            if (isRunning) {
                wakeWordDetector.startListening()
            }
        }

        Log.d(TAG, "📦 Initializing Vosk model...")
        wakeWordDetector.initModel()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        Log.d(TAG, "🔥 onStartCommand: action=${intent?.action}")

        if (intent?.action == ACTION_STOP_AND_SAVE) {
            handleStopAndSaveRequest(intent)
            return START_STICKY
        }

        currentTtlMinutes = intent?.getIntExtra("ttlMinutes", 15) ?: 15
        selectedProfileId = intent?.getStringExtra("profileId")

        // 🆕 Extract user data from intent
        userId = intent?.getStringExtra("userId")
        userName = intent?.getStringExtra("userName")
        userEmail = intent?.getStringExtra("userEmail")
        userPhone = intent?.getStringExtra("userPhone")

        Log.d(
            TAG,
            "⚙️ Starting service: ttl=$currentTtlMinutes, profileId=$selectedProfileId"
        )
        Log.d(TAG, "👤 User Info:")
        Log.d(TAG, "   ID: $userId")
        Log.d(TAG, "   Name: $userName")
        Log.d(TAG, "   Email: $userEmail")
        Log.d(TAG, "   Phone: $userPhone")

        // 🆕 Initialize SosHandler with user data
        sosHandler = SosHandler(
            context = this,
            userId = userId ?: "",
            userName = userName ?: "Unknown User",
            userEmail = userEmail,
            userPhone = userPhone
        )

        evidenceRecorder.setProfileId(selectedProfileId)

        saveServiceStatus(currentTtlMinutes)
        scheduleStopAfter(currentTtlMinutes)
        loadWakeWords()

        // Start in listening mode
        startForeground(NOTIFICATION_ID, createListeningNotification(currentTtlMinutes))

        return START_STICKY
    }

    private fun handleStopAndSaveRequest(intent: Intent) {
        Log.d(TAG, "🛑 Handling stop and save request")
        val resultReceiver = intent.getParcelableExtra<ResultReceiver>(EXTRA_RESULT_RECEIVER)
        evidenceRecorder.stopAndFinalize { filePath, durationMs, wakeWord, category ->
            // After manual stop, if service still running (TTL not hit), revert notification to Listening
            if (isRunning) {
                updateOngoingNotification(createListeningNotification(currentTtlMinutes))
            }
            val bundle = Bundle().apply {
                putString("filePath", filePath ?: "")
                putLong("durationMs", durationMs ?: 0L)
                putString("profileId", selectedProfileId ?: "")
                putString("wakeWord", wakeWord ?: "")
                putString("category", category ?: "")
            }
            resultReceiver?.send(Activity.RESULT_OK, bundle)
        }
    }

    private fun saveServiceStatus(ttlMinutes: Int) {
        val now = System.currentTimeMillis()
        val ends = now + (ttlMinutes * 60_000L)

        getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit()
            .putBoolean(K_RUNNING, true)
            .putInt(K_TTL, ttlMinutes)
            .putString(K_PROFILE_ID, selectedProfileId ?: "")
            .putLong(K_STARTED_AT, now)
            .putLong(K_ENDS_AT, ends)
            // 🆕 Save user data to SharedPreferences
            .putString(K_USER_ID, userId)
            .putString(K_USER_NAME, userName)
            .putString(K_USER_EMAIL, userEmail)
            .putString(K_USER_PHONE, userPhone)
            .apply()
    }

    private fun scheduleStopAfter(ttlMinutes: Int) {
        stopHandler?.removeCallbacks(stopRunnable ?: Runnable {})
        if (ttlMinutes <= 0) return

        val delayMs = ttlMinutes * 60_000L
        if (stopHandler == null) {
            stopHandler = Handler(Looper.getMainLooper())
        }

        stopRunnable = Runnable {
            Log.d(TAG, "⏰ TTL reached ($ttlMinutes min). Stopping service.")
            evidenceRecorder.stopAndFinalize { _, _, _, _ ->
                stopSelf()
            }
        }
        stopHandler?.postDelayed(stopRunnable!!, delayMs)
    }

    private fun loadWakeWords() {
        val db = BraveHavenDbHelper(this)
        val wakeWords = db.getAllWakeWords()
        Log.d(TAG, "📋 Loading ${wakeWords.size} wake words from database")

        wakeWords.forEach { ww ->
            Log.d(TAG, "  - '${ww.text}' (${ww.category})")
        }

        wakeWordDetector.setPhrases(wakeWords)
    }

    private fun handleWakeWordDetection(wakeWord: String, category: String) {
        Log.d(
            TAG,
            "✅ 🎯 WAKE WORD DETECTED: '$wakeWord' → category='$category' | profileId=$selectedProfileId"
        )

        val categoryLower = category.lowercase()
        Log.d(TAG, "🔀 Routing to category handler: '$categoryLower'")

        when (categoryLower) {
            "sos" -> {
                // SOS: send messages ONLY – do NOT start any recording here
                Log.d(TAG, "🚨 Triggering SOS handler (no recording).")
                sosHandler.handleSos(
                    wakeWord = wakeWord,
                    profileId = selectedProfileId
                )
                // Keep existing recording state unchanged if evidence is already running
            }

            "evidence" -> {
                // Evidence: start/keep CONTINUOUS recording until stop/TTL/service destroy
                if (!evidenceRecorder.isRecording()) {
                    Log.d(TAG, "🎙️ Starting continuous evidence recording…")
                    evidenceRecorder.startRecording(wakeWord, category)
                    // Update foreground notification to reflect recording state
                    updateOngoingNotification(createRecordingNotification())
                } else {
                    Log.d(TAG, "ℹ️ Evidence recording already active; continuing.")
                }
            }

            else -> {
                Log.w(TAG, "⚠️ Unknown category: $category")
            }
        }

        showWakeWordNotification(wakeWord, category)
    }

    private fun showWakeWordNotification(wakeWord: String, category: String) {
        val nm = getSystemService(NOTIFICATION_SERVICE) as NotificationManager
        val notification = NotificationCompat.Builder(this, ALERT_CHANNEL_ID)
            .setContentTitle("🚨 Wake Word Detected!")
            .setContentText("'$wakeWord' • $category")
            .setSmallIcon(android.R.drawable.ic_dialog_alert)
            .setPriority(NotificationCompat.PRIORITY_HIGH)
            .setAutoCancel(true)
            .setVibrate(longArrayOf(0, 500, 200, 500))
            .build()
        nm.notify(System.currentTimeMillis().toInt(), notification)
        Log.d(TAG, "🔔 Notification shown for wake word detection")
    }

    private fun createListeningNotification(ttlMinutes: Int): Notification {
        return NotificationCompat.Builder(this, CHANNEL_ID)
            .setContentTitle("Wake Word Detector")
            .setContentText("Listening for $ttlMinutes min…")
            .setSmallIcon(android.R.drawable.ic_btn_speak_now)
            .setPriority(NotificationCompat.PRIORITY_MIN)
            .setOngoing(true)
            .setShowWhen(false)
            .build()
    }

    private fun createRecordingNotification(): Notification {
        return NotificationCompat.Builder(this, CHANNEL_ID)
            .setContentTitle("Recording evidence…")
            .setContentText("Tap Stop in app to save, or wait for TTL/end.")
            .setSmallIcon(android.R.drawable.ic_media_play)
            .setPriority(NotificationCompat.PRIORITY_LOW)
            .setOngoing(true)
            .setShowWhen(false)
            .build()
    }

    private fun updateOngoingNotification(notification: Notification) {
        val nm = getSystemService(NOTIFICATION_SERVICE) as NotificationManager
        // Update the foreground notification content
        nm.notify(NOTIFICATION_ID, notification)
    }

    private fun createNotificationChannels() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return

        val nm = getSystemService(NotificationManager::class.java)

        nm?.createNotificationChannel(
            NotificationChannel(
                CHANNEL_ID,
                "Wake Word Service",
                NotificationManager.IMPORTANCE_MIN
            ).apply {
                description = "Background listening service"
                setShowBadge(false)
                enableVibration(false)
                setSound(null, null)
            }
        )

        nm?.createNotificationChannel(
            NotificationChannel(
                ALERT_CHANNEL_ID,
                "Wake Word Alerts",
                NotificationManager.IMPORTANCE_HIGH
            ).apply {
                description = "Notifications when wake words are detected"
                setShowBadge(true)
                enableVibration(true)
            }
        )
    }

    override fun onDestroy() {
        super.onDestroy()
        Log.d(TAG, "💀 Service onDestroy")

        isRunning = false

        stopHandler?.removeCallbacks(stopRunnable ?: Runnable {})
        wakeWordDetector.stopListening()

        getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit()
            .putBoolean(K_RUNNING, false)
            .remove(K_TTL)
            .remove(K_PROFILE_ID)
            .remove(K_STARTED_AT)
            .remove(K_ENDS_AT)
            // 🆕 Clear user data
            .remove(K_USER_ID)
            .remove(K_USER_NAME)
            .remove(K_USER_EMAIL)
            .remove(K_USER_PHONE)
            .apply()

        val latch = CountDownLatch(1)
        evidenceRecorder.stopAndFinalize { _, _, _, _ ->
            latch.countDown()
        }

        try {
            latch.await(3000, java.util.concurrent.TimeUnit.MILLISECONDS)
        } catch (_: Exception) {
        }

        Log.d(TAG, "👋 Service destroyed")
    }

    override fun onBind(intent: Intent?): IBinder? = null
}