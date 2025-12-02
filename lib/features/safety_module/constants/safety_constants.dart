// lib/features/safety_module/constants/safety_constants.dart

class SafetyConstants {
  // Categories
  static const String categorySos = 'sos';
  static const String categoryEvidence = 'evidence';

  // Service defaults - Updated TTL values
  static const List<int> allowedTTLMinutes = [
    30, // 30 minutes
    60, // 1 hour
    240, // 4 hours
    480, // 8 hours
    720, // 12 hours
    1440, // 1 day (24 hours)
    4320, // 3 days (72 hours)
  ];

  static const int defaultTTLMinutes = 60; // Default 1 hour

  // TTL Display Labels
  static const Map<int, String> ttlLabels = {
    30: '30 minutes',
    60: '1 hour',
    240: '4 hours',
    480: '8 hours',
    720: '12 hours',
    1440: '1 day',
    4320: '3 days',
  };

  // Audio
  static const String audioFileExtension = '.wav';
  static const String audioDirectoryName = 'wake_words';
  static const String evidenceDirectoryName = 'evidence_recordings';

  // Database
  static const String tableWakeWords = 'wake_words';
  static const String tableEvidence = 'evidence';
  static const String tableSos = 'sos_history';

  // Method channels
  static const String methodChannel = 'com.wakeword.detector/audio';

  // Messages
  static const String defaultSosMessage =
      'Emergency! I need immediate help. Please check my location and contact me as soon as possible.';
}
