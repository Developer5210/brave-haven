// lib/features/wake_words/data/models/service_status_model.dart

import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/service_status_entity.dart';

class ServiceStatusModel {
  final bool? running;
  final int? ttlMinutes;
  final int? endsAt;
  final String? profileId;
  final String? profileName;

  const ServiceStatusModel({
    this.running,
    this.ttlMinutes,
    this.endsAt,
    this.profileId,
    this.profileName,
  });

  // ---- Validation ----
  Failure? validate() {
    final errors = <String>[];
    if (running == null) errors.add('Running status is missing');
    if (ttlMinutes == null) errors.add('TTL minutes is missing');
    if (endsAt == null) errors.add('End time is missing');
    if ((profileId?.trim() ?? '').isEmpty) errors.add('Profile ID is missing');
    if ((profileName?.trim() ?? '').isEmpty)
      errors.add('Profile name is missing');

    return errors.isEmpty ? null : ValidationFailure(errors.join('; '));
  }

  factory ServiceStatusModel.fromDbRow(Map<String, dynamic> map) {
    return ServiceStatusModel(
      running: (map['running'] == true),
      ttlMinutes: (map['ttlMinutes'] as num?)?.toInt(),
      endsAt: (map['endsAt'] as num?)?.toInt(),
      profileId: (map['profileId'] as String?)?.trim(),
      profileName: (map['profileName'] as String?)?.trim(),
    );
  }

  Either<Failure, ServiceStatusEntity> toEntitySafe() {
    final err = validate();
    if (err != null) return Left(err);

    return Right(
      ServiceStatusEntity(
        running: running!,
        ttlMinutes: ttlMinutes!,
        endsAt: endsAt!,
        profileId: profileId!,
        profileName: profileName!,
      ),
    );
  }
}
