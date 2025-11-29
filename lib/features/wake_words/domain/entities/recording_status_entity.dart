// lib/features/wake_words/domain/entities/recording_status_entity.dart

class RecordingStatusEntity {
  final bool active;
  final int startedAt;
  final int elapsedMs;
  final String filePath;
  final String profileId;
  final String wakeWord;
  final String category;

  const RecordingStatusEntity({
    required this.active,
    required this.startedAt,
    required this.elapsedMs,
    required this.filePath,
    required this.profileId,
    required this.wakeWord,
    required this.category,
  });

  bool get isRecording => active && filePath.isNotEmpty;
}
