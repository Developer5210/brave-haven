//

import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/recording_result_entity.dart';

class SafeWordRecordingResultModel {
  final String? text;
  final String? audioPath;

  const SafeWordRecordingResultModel({this.text, this.audioPath});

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

  factory SafeWordRecordingResultModel.fromJson(Map<String, dynamic> json) {
    return SafeWordRecordingResultModel(
      text: json['text'] as String?,
      audioPath: json['audioPath'] as String?,
    );
  }

  // ---- Entity Mapping ----
  Either<Failure, SafetyWordRecordingResultEntity> toEntitySafe() {
    final err = validate();
    if (err != null) return Left(err);

    return Right(
      SafetyWordRecordingResultEntity(text: text!, audioPath: audioPath!),
    );
  }
}
