// lib/features/wake_words/data/models/recording_result_model.dart

import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/recording_result_entity.dart';

class RecordingResultModel {
  final String? text;
  final String? audioPath;

  const RecordingResultModel({this.text, this.audioPath});

  // ---- Validation ----
  Failure? validate() {
    final errors = <String>[];

    if (text != null) {
      if (text!.trim().isEmpty) errors.add('No speech detected');
    } else {
      errors.add('Text is required');
    }

    if ((audioPath ?? '').trim().isEmpty) {
      errors.add('Audio path is required');
    }

    return errors.isEmpty ? null : ValidationFailure(errors.join('; '));
  }

  factory RecordingResultModel.fromJson(Map<String, dynamic> json) {
    return RecordingResultModel(
      text: json['text'] as String?,
      audioPath: json['audioPath'] as String?,
    );
  }

  // ---- Entity Mapping ----
  Either<Failure, RecordingResultEntity> toEntitySafe() {
    final err = validate();
    if (err != null) return Left(err);

    return Right(RecordingResultEntity(text: text!, audioPath: audioPath!));
  }
}
