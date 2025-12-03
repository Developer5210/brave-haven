//

class SafetyWordEntity {
  final String safetyWordId;
  final String userId;
  final String text;
  final String? audioPath;
  final String? audioUrl;
  final String category; // "sos" / "evidence"
  final bool isSynced;
  final DateTime lastModifiedAt;
  final String? syncError;

  const SafetyWordEntity({
    required this.safetyWordId,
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
