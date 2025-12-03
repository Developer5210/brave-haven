//

import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/safety_word_entity.dart';

class SafetyWordModel {
  final String safetyWordId;
  final String userId;
  final String text;
  final String? audioPath;
  final String? audioUrl;
  final String category; // 'sos' | 'evidence'
  final bool isSynced;
  final DateTime lastModifiedAt;
  final String? syncError;

  const SafetyWordModel({
    required this.safetyWordId,
    required this.userId,
    required this.text,
    this.audioPath,
    this.audioUrl,
    required this.category,
    required this.isSynced,
    required this.lastModifiedAt,
    this.syncError,
  });

  // ---- Validation ----
  Failure? validate() {
    final errors = <String>[];

    if (safetyWordId.trim().isEmpty) {
      errors.add('Safety word ID is required');
    }
    if (userId.trim().isEmpty) {
      errors.add('User ID is required');
    }
    if (text.trim().isEmpty) {
      errors.add('Text is required');
    }

    final categoryLower = category.trim().toLowerCase();
    if (categoryLower != 'sos' && categoryLower != 'evidence') {
      errors.add('Category must be either "sos" or "evidence"');
    }

    return errors.isEmpty ? null : ValidationFailure(errors.join('; '));
  }

  // ---- Database Mapping ----
  Map<String, dynamic> toJson() => {
    'wake_word_id': safetyWordId,
    'user_id': userId,
    'text': text,
    'audio_path': audioPath,
    'audio_url': audioUrl,
    'category': category.toLowerCase(),
    'is_synced': isSynced ? 'true' : 'false',
    'last_modified_at': lastModifiedAt.toIso8601String(),
    'sync_error': syncError,
  };

  factory SafetyWordModel.fromJson(Map<String, dynamic> json) {
    String _str(dynamic v) => v?.toString() ?? '';

    bool _bool(dynamic v) {
      if (v is bool) return v;
      final s = _str(v).toLowerCase().trim();
      return s == 'true' || s == '1' || s == 'yes';
    }

    DateTime _date(dynamic v) =>
        v is DateTime ? v : DateTime.tryParse(_str(v)) ?? DateTime.now();

    return SafetyWordModel(
      safetyWordId: _str(json['wake_word_id']),
      userId: _str(json['user_id']),
      text: _str(json['text']),
      audioPath: json['audio_path'] as String?,
      audioUrl: json['audio_url'] as String?,
      category: _str(json['category']).toLowerCase(),
      isSynced: _bool(json['is_synced']),
      lastModifiedAt: _date(json['last_modified_at']),
      syncError: json['sync_error'] as String?,
    );
  }

  // ---- Entity Conversion ----
  Either<Failure, SafetyWordEntity> toEntitySafe() {
    final error = validate();
    if (error != null) return Left(error);

    return Right(
      SafetyWordEntity(
        safetyWordId: safetyWordId,
        userId: userId,
        text: text,
        audioPath: audioPath,
        audioUrl: audioUrl,
        category: category,
        isSynced: isSynced,
        lastModifiedAt: lastModifiedAt,
        syncError: syncError,
      ),
    );
  }

  factory SafetyWordModel.fromEntity(SafetyWordEntity entity) =>
      SafetyWordModel(
        safetyWordId: entity.safetyWordId,
        userId: entity.userId,
        text: entity.text,
        audioPath: entity.audioPath,
        audioUrl: entity.audioUrl,
        category: entity.category,
        isSynced: entity.isSynced,
        lastModifiedAt: entity.lastModifiedAt,
        syncError: entity.syncError,
      );

  SafetyWordModel copyWith({
    String? safetyWordId,
    String? userId,
    String? text,
    String? audioPath,
    String? audioUrl,
    String? category,
    bool? isSynced,
    DateTime? lastModifiedAt,
    String? syncError,
  }) {
    return SafetyWordModel(
      safetyWordId: safetyWordId ?? this.safetyWordId,
      userId: userId ?? this.userId,
      text: text ?? this.text,
      audioPath: audioPath ?? this.audioPath,
      audioUrl: audioUrl ?? this.audioUrl,
      category: category ?? this.category,
      isSynced: isSynced ?? this.isSynced,
      lastModifiedAt: lastModifiedAt ?? this.lastModifiedAt,
      syncError: syncError,
    );
  }
}
