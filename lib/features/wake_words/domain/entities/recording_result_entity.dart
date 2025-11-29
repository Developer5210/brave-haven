// lib/features/wake_words/domain/entities/recording_result_entity.dart

class RecordingResultEntity {
  final String text;
  final String audioPath;

  const RecordingResultEntity({required this.text, required this.audioPath});
}
