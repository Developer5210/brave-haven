import 'dart:io';
import 'package:flutter/services.dart';

class PermissionService {
  static const MethodChannel _channel = MethodChannel('com.wakeword.detector/permissions');

  // MARK: - Microphone Permission

  static Future<bool> checkMicrophonePermission() async {
    try {
      final bool hasPermission = await _channel.invokeMethod('checkMicrophonePermission');
      return hasPermission;
    } catch (e) {
      print('Error checking microphone permission: $e');
      return false;
    }
  }

  static Future<bool> requestMicrophonePermission() async {
    try {
      final bool granted = await _channel.invokeMethod('requestMicrophonePermission');
      return granted;
    } catch (e) {
      print('Error requesting microphone permission: $e');
      return false;
    }
  }

  // MARK: - Speech Recognition Permission

  static Future<bool> checkSpeechPermission() async {
    try {
      final bool hasPermission = await _channel.invokeMethod('checkSpeechPermission');
      return hasPermission;
    } catch (e) {
      print('Error checking speech permission: $e');
      return false;
    }
  }

  static Future<bool> requestSpeechPermission() async {
    try {
      final bool granted = await _channel.invokeMethod('requestSpeechPermission');
      return granted;
    } catch (e) {
      print('Error requesting speech permission: $e');
      return false;
    }
  }

  // MARK: - Location When In Use Permission

  static Future<bool> checkLocationWhenInUsePermission() async {
    try {
      final bool hasPermission = await _channel.invokeMethod('checkLocationWhenInUsePermission');
      return hasPermission;
    } catch (e) {
      print('Error checking location when in use permission: $e');
      return false;
    }
  }

  static Future<bool> requestLocationWhenInUsePermission() async {
    try {
      final bool granted = await _channel.invokeMethod('requestLocationWhenInUsePermission');
      return granted;
    } catch (e) {
      print('Error requesting location when in use permission: $e');
      return false;
    }
  }

  // MARK: - Location Always Permission

  static Future<bool> checkLocationAlwaysPermission() async {
    try {
      final bool hasPermission = await _channel.invokeMethod('checkLocationAlwaysPermission');
      return hasPermission;
    } catch (e) {
      print('Error checking location always permission: $e');
      return false;
    }
  }

  static Future<bool> requestLocationAlwaysPermission() async {
    try {
      final bool granted = await _channel.invokeMethod('requestLocationAlwaysPermission');
      return granted;
    } catch (e) {
      print('Error requesting location always permission: $e');
      return false;
    }
  }

  // MARK: - Contacts Permission

  static Future<bool> checkContactsPermission() async {
    try {
      final bool hasPermission = await _channel.invokeMethod('checkContactsPermission');
      return hasPermission;
    } catch (e) {
      print('Error checking contacts permission: $e');
      return false;
    }
  }

  static Future<bool> requestContactsPermission() async {
    try {
      final bool granted = await _channel.invokeMethod('requestContactsPermission');
      return granted;
    } catch (e) {
      print('Error requesting contacts permission: $e');
      return false;
    }
  }

  // MARK: - Check All Permissions

  static Future<Map<String, bool>> checkAllPermissions() async {
    try {
      final Map<dynamic, dynamic> permissions = await _channel.invokeMethod('checkAllPermissions');
      return permissions.map((key, value) => MapEntry(key.toString(), value as bool));
    } catch (e) {
      print('Error checking all permissions: $e');
      return {
        'microphone': false,
        'speech': false,
        'locationWhenInUse': false,
        'locationAlways': false,
        'contacts': false,
      };
    }
  }

  // MARK: - Open App Settings

  static Future<void> openAppSettings() async {
    try {
      await _channel.invokeMethod('openAppSettings');
    } catch (e) {
      print('Error opening app settings: $e');
    }
  }
}