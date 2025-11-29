// lib/features/wake_words/data/models/service_config_model.dart

import '../../../../core/errors/failures.dart';

class ServiceConfigModel {
  final int? ttlMinutes;
  final String? profileId;
  final String? message;

  const ServiceConfigModel({this.ttlMinutes, this.profileId, this.message});

  Failure? validate() {
    final errors = <String>[];
    if (ttlMinutes == null) errors.add('TTL minutes required');
    if ((profileId ?? '').trim().isEmpty) errors.add('Profile ID required');
    if ((message ?? '').trim().isEmpty) errors.add('Message required');

    return errors.isEmpty ? null : ValidationFailure(errors.join('; '));
  }

  Map<String, dynamic> toJson() => {
    'ttlMinutes': ttlMinutes,
    'profileId': profileId,
    'message': message,
  };
}
