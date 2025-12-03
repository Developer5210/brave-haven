// lib/features/wake_words/data/models/service_config_model.dart

import '../../../../core/errors/failures.dart';

class ServiceConfigModel {
  final int? ttlMinutes;
  final String? profileId;

  // User data fields
  final String? userId;
  final String? userName;
  final String? userEmail;
  final String? userPhone;

  const ServiceConfigModel({
    this.ttlMinutes,
    this.profileId,
    this.userId,
    this.userName,
    this.userEmail,
    this.userPhone,
  });

  Failure? validate() {
    if (ttlMinutes == null || ttlMinutes! <= 0) {
      return ValidationFailure('TTL minutes must be positive');
    }
    if (profileId == null || profileId!.isEmpty) {
      return ValidationFailure('Profile ID is required');
    }
    if (userId == null || userId!.isEmpty) {
      return ValidationFailure('User ID is required');
    }
    if (userName == null || userName!.isEmpty) {
      return ValidationFailure('User name is required');
    }
    return null;
  }

  Map<String, dynamic> toJson() {
    return {
      'ttlMinutes': ttlMinutes,
      'profileId': profileId,
      'userId': userId ?? '',
      'userName': userName ?? '',
      'userEmail': userEmail ?? '',
      'userPhone': userPhone ?? '',
    };
  }
}
