// lib/features/wake_words/domain/entities/wake_word_entity.dart

class WakeWordEntity {
  final String wakeWordId;
  final String userId;
  final String text;
  final String? audioPath;
  final String? audioUrl;
  final String category; // "sos" / "evidence"
  final bool isSynced;
  final DateTime lastModifiedAt;
  final String? syncError;

  const WakeWordEntity({
    required this.wakeWordId,
    required this.userId,
    required this.text,
    required this.audioPath,
    required this.audioUrl,
    required this.category,
    required this.isSynced,
    required this.lastModifiedAt,
    required this.syncError,
  });
}
