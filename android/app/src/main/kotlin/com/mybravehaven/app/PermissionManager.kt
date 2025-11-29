package com.mybravehaven.app

import android.Manifest
import android.app.Activity
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.provider.Settings
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.PluginRegistry

class PermissionManager(
    private val activity: Activity,
    private val context: Context
) : PluginRegistry.RequestPermissionsResultListener {

    companion object {
        private const val TAG = "PermissionManager"

        // Permission request codes
        private const val REQUEST_MICROPHONE = 1001
        private const val REQUEST_SPEECH = 1002
        private const val REQUEST_LOCATION = 1003
        private const val REQUEST_LOCATION_BACKGROUND = 1004
        private const val REQUEST_CONTACTS = 1005

        // Permission strings
        private const val PERM_MICROPHONE = Manifest.permission.RECORD_AUDIO
        private const val PERM_LOCATION_FINE = Manifest.permission.ACCESS_FINE_LOCATION
        private const val PERM_LOCATION_COARSE = Manifest.permission.ACCESS_COARSE_LOCATION
        private const val PERM_CONTACTS_READ = Manifest.permission.READ_CONTACTS

        // Background location (API 29+)
        private const val PERM_LOCATION_BACKGROUND = "android.permission.ACCESS_BACKGROUND_LOCATION"
    }

    private var pendingResult: MethodChannel.Result? = null
    private var currentRequestCode: Int = 0

    // MARK: - Microphone Permission

    fun checkMicrophonePermission(): Boolean {
        val granted = ContextCompat.checkSelfPermission(
            context,
            PERM_MICROPHONE
        ) == PackageManager.PERMISSION_GRANTED

        android.util.Log.d(TAG, "Microphone permission check: $granted")
        return granted
    }

    fun requestMicrophonePermission(result: MethodChannel.Result) {
        if (checkMicrophonePermission()) {
            android.util.Log.d(TAG, "Microphone permission already granted")
            result.success(true)
            return
        }

        pendingResult = result
        currentRequestCode = REQUEST_MICROPHONE

        android.util.Log.d(TAG, "Requesting microphone permission")
        ActivityCompat.requestPermissions(
            activity,
            arrayOf(PERM_MICROPHONE),
            REQUEST_MICROPHONE
        )
    }

    // MARK: - Speech Recognition Permission
    // Note: Android doesn't require separate speech recognition permission
    // It uses the same microphone permission

    fun checkSpeechPermission(): Boolean {
        // On Android, speech recognition uses microphone permission
        return checkMicrophonePermission()
    }

    fun requestSpeechPermission(result: MethodChannel.Result) {
        // On Android, speech recognition uses microphone permission
        requestMicrophonePermission(result)
    }

    // MARK: - Location Permission

    fun checkLocationWhenInUsePermission(): Boolean {
        val fineGranted = ContextCompat.checkSelfPermission(
            context,
            PERM_LOCATION_FINE
        ) == PackageManager.PERMISSION_GRANTED

        val coarseGranted = ContextCompat.checkSelfPermission(
            context,
            PERM_LOCATION_COARSE
        ) == PackageManager.PERMISSION_GRANTED

        val granted = fineGranted || coarseGranted
        android.util.Log.d(TAG, "Location When In Use permission check: $granted")
        return granted
    }

    fun requestLocationWhenInUsePermission(result: MethodChannel.Result) {
        if (checkLocationWhenInUsePermission()) {
            android.util.Log.d(TAG, "Location permission already granted")
            result.success(true)
            return
        }

        pendingResult = result
        currentRequestCode = REQUEST_LOCATION

        android.util.Log.d(TAG, "Requesting location permission")
        ActivityCompat.requestPermissions(
            activity,
            arrayOf(PERM_LOCATION_FINE, PERM_LOCATION_COARSE),
            REQUEST_LOCATION
        )
    }

    fun checkLocationAlwaysPermission(): Boolean {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            val backgroundGranted = ContextCompat.checkSelfPermission(
                context,
                PERM_LOCATION_BACKGROUND
            ) == PackageManager.PERMISSION_GRANTED

            android.util.Log.d(TAG, "Location Always permission check: $backgroundGranted")
            return backgroundGranted && checkLocationWhenInUsePermission()
        }

        // For older versions, "always" is same as "when in use"
        return checkLocationWhenInUsePermission()
    }

    fun requestLocationAlwaysPermission(result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            // First, ensure we have when-in-use permission
            if (!checkLocationWhenInUsePermission()) {
                android.util.Log.d(TAG, "Need when-in-use permission first")
                result.success(false)
                return
            }

            if (checkLocationAlwaysPermission()) {
                android.util.Log.d(TAG, "Background location already granted")
                result.success(true)
                return
            }

            pendingResult = result
            currentRequestCode = REQUEST_LOCATION_BACKGROUND

            android.util.Log.d(TAG, "Requesting background location permission")
            ActivityCompat.requestPermissions(
                activity,
                arrayOf(PERM_LOCATION_BACKGROUND),
                REQUEST_LOCATION_BACKGROUND
            )
        } else {
            // For older versions, "always" is same as "when in use"
            requestLocationWhenInUsePermission(result)
        }
    }

    // MARK: - Contacts Permission

    fun checkContactsPermission(): Boolean {
        val granted = ContextCompat.checkSelfPermission(
            context,
            PERM_CONTACTS_READ
        ) == PackageManager.PERMISSION_GRANTED

        android.util.Log.d(TAG, "Contacts permission check: $granted")
        return granted
    }

    fun requestContactsPermission(result: MethodChannel.Result) {
        if (checkContactsPermission()) {
            android.util.Log.d(TAG, "Contacts permission already granted")
            result.success(true)
            return
        }

        pendingResult = result
        currentRequestCode = REQUEST_CONTACTS

        android.util.Log.d(TAG, "Requesting contacts permission")
        ActivityCompat.requestPermissions(
            activity,
            arrayOf(PERM_CONTACTS_READ),
            REQUEST_CONTACTS
        )
    }

    // MARK: - Check All Permissions

    fun checkAllPermissions(): Map<String, Boolean> {
        return hashMapOf(
            "microphone" to checkMicrophonePermission(),
            "speech" to checkSpeechPermission(),
            "locationWhenInUse" to checkLocationWhenInUsePermission(),
            "locationAlways" to checkLocationAlwaysPermission(),
            "contacts" to checkContactsPermission()
        )
    }

    // MARK: - Open App Settings

    fun openAppSettings() {
        android.util.Log.d(TAG, "Opening app settings")
        val intent = Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
            data = Uri.fromParts("package", context.packageName, null)
            flags = Intent.FLAG_ACTIVITY_NEW_TASK
        }
        activity.startActivity(intent)
    }

    // MARK: - Permission Result Handler

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ): Boolean {
        android.util.Log.d(TAG, "onRequestPermissionsResult: requestCode=$requestCode")

        if (requestCode != currentRequestCode || pendingResult == null) {
            return false
        }

        val granted = grantResults.isNotEmpty() &&
                grantResults.all { it == PackageManager.PERMISSION_GRANTED }

        android.util.Log.d(TAG, "Permission result: $granted")

        pendingResult?.success(granted)
        pendingResult = null
        currentRequestCode = 0

        return true
    }
}