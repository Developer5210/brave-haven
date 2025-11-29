// lib/features/notes/data/models/notes_model.dart
import 'package:dartz/dartz.dart';

import '../../../../core/errors/error.dart';
import '../../domain/entities/notes_entity.dart';

/// Data model for notes with JSON serialization and validation
class NotesModel {
  final String? notesId;
  final String? userId;
  final String? title;
  final String? detail;
  final bool? isSecret;
  final bool? isSynced;
  final DateTime? lastModifiedAt;
  final String? syncError;

  const NotesModel({
    this.notesId,
    this.userId,
    this.title,
    this.detail,
    this.isSecret,
    this.isSynced,
    this.lastModifiedAt,
    this.syncError,
  });

  /// Create a copy with modified fields
  NotesModel copyWith({
    String? notesId,
    String? userId,
    String? title,
    String? detail,
    bool? isSecret,
    bool? isSynced,
    DateTime? lastModifiedAt,
    String? syncError,
  }) {
    return NotesModel(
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

  /// Validate the model and return error if invalid
  MyError? validate() {
    final errors = <String>[];

    if (notesId?.isEmpty ?? true) errors.add('Notes ID is required');
    if (userId?.isEmpty ?? true) errors.add('User ID is required');
    if (title?.trim().isEmpty ?? true) errors.add('Title is required');
    if (detail?.trim().isEmpty ?? true) errors.add('Detail is required');
    if (isSecret == null) errors.add('Secret status is required');
    if (isSynced == null) errors.add('Sync status is required');
    if (lastModifiedAt == null) errors.add('Date is required');

    if (errors.isNotEmpty) return MyError(errors.join('; '));
    return null;
  }

  /// Convert to JSON for database storage
  Map<String, dynamic> toJson() {
    return {
      'notes_id': notesId,
      'user_id': userId,
      'title': title,
      'detail': detail,
      'is_secret': _boolToString(isSecret),
      'is_synced': _boolToString(isSynced),
      'last_modified_at': (lastModifiedAt ?? DateTime.now()).toIso8601String(),
      'sync_error': syncError,
    };
  }

  /// Convert from JSON (database row)
  factory NotesModel.fromJson(Map<String, dynamic> json) {
    return NotesModel(
      notesId: json['notes_id'] as String?,
      userId: json['user_id'] as String?,
      title: json['title'] as String?,
      detail: json['detail'] as String?,
      isSecret: _parseBool(json['is_secret']),
      isSynced: _parseBool(json['is_synced']),
      lastModifiedAt: _parseDate(json['last_modified_at']),
      syncError: json['sync_error'] as String?,
    );
  }

  /// Convert from domain entity
  factory NotesModel.fromEntity(NotesEntity entity) {
    return NotesModel(
      notesId: entity.notesId,
      userId: entity.userId,
      title: entity.title,
      detail: entity.detail,
      isSecret: entity.isSecret,
      isSynced: entity.isSynced,
      lastModifiedAt: entity.lastModifiedAt,
      syncError: entity.syncError,
    );
  }

  /// Safely convert to domain entity with validation
  Either<MyError, NotesEntity> toEntitySafe() {
    final error = validate();
    if (error != null) return Left(error);

    return Right(
      NotesEntity(
        notesId: notesId!,
        userId: userId!,
        title: title!,
        detail: detail!,
        isSecret: isSecret!,
        isSynced: isSynced!,
        lastModifiedAt: lastModifiedAt!,
        syncError: syncError,
      ),
    );
  }

  // ========== Helper Methods ==========

  static String _boolToString(bool? value) {
    return (value ?? false) ? 'true' : 'false';
  }

  static bool _parseBool(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) {
      final normalized = value.trim().toLowerCase();
      return normalized == 'true' || normalized == '1' || normalized == 'yes';
    }
    return false;
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    if (value is int) {
      return DateTime.fromMillisecondsSinceEpoch(value, isUtc: true);
    }

    // Handle Firestore Timestamp
    if (value.runtimeType.toString() == 'Timestamp') {
      try {
        final milliseconds = (value as dynamic).millisecondsSinceEpoch as int;
        return DateTime.fromMillisecondsSinceEpoch(milliseconds, isUtc: true);
      } catch (_) {
        return null;
      }
    }

    return null;
  }
}
