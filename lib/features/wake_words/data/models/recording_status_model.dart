// lib/features/wake_words/data/models/recording_status_model.dart

import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/recording_status_entity.dart';

class RecordingStatusModel {
  final bool active;
  final int startedAt;
  final int elapsedMs;
  final String filePath;
  final String profileId;
  final String wakeWord;
  final String category;

  const RecordingStatusModel({
    required this.active,
    required this.startedAt,
    required this.elapsedMs,
    required this.filePath,
    required this.profileId,
    required this.wakeWord,
    required this.category,
  });

  factory RecordingStatusModel.fromNative(Map<String, dynamic> map) {
    return RecordingStatusModel(
      active: map['active'] as bool? ?? false,
      startedAt: map['startedAt'] as int? ?? 0,
      elapsedMs: map['elapsedMs'] as int? ?? 0,
      filePath: map['filePath'] as String? ?? '',
      profileId: map['profileId'] as String? ?? '',
      wakeWord: map['wakeWord'] as String? ?? '',
      category: map['category'] as String? ?? '',
    );
  }

  Either<Failure, RecordingStatusEntity> toEntitySafe() {
    return Right(
      RecordingStatusEntity(
        active: active,
        startedAt: startedAt,
        elapsedMs: elapsedMs,
        filePath: filePath,
        profileId: profileId,
        wakeWord: wakeWord,
        category: category,
      ),
    );
  }
}
