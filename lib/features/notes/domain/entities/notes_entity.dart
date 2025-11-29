// lib/features/notes/domain/entities/notes_entity.dart

/// Domain entity representing a note
/// This is the core business object used throughout the domain layer
class NotesEntity {
  final String notesId;
  final String userId;
  final String title;
  final String detail;
  final bool isSecret;
  final bool isSynced;
  final DateTime lastModifiedAt;
  final String? syncError;

  const NotesEntity({
    required this.notesId,
    required this.userId,
    required this.title,
    required this.detail,
    required this.isSecret,
    required this.isSynced,
    required this.lastModifiedAt,
    this.syncError,
  });

  /// Create a copy with modified fields
  NotesEntity copyWith({
    String? notesId,
    String? userId,
    String? title,
    String? detail,
    bool? isSecret,
    bool? isSynced,
    DateTime? lastModifiedAt,
    String? syncError,
  }) {
    return NotesEntity(
      notesId: notesId ?? this.notesId,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      detail: detail ?? this.detail,
      isSecret: isSecret ?? this.isSecret,
      isSynced: isSynced ?? this.isSynced,
      lastModifiedAt: lastModifiedAt ?? this.lastModifiedAt,
      syncError: syncError ?? this.syncError,
    );
  }
}
