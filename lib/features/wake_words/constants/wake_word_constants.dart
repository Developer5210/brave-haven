// lib/features/wake_words/constants/wake_word_constants.dart

class WakeWordConstants {
  // Categories
  static const String categorySos = 'sos';
  static const String categoryEvidence = 'evidence';

  // Service defaults
  static const List<int> allowedTTLMinutes = [5, 10, 15, 20, 25, 30];
  static const int defaultTTLMinutes = 15;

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
