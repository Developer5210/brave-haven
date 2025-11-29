// lib/features/wake_words/presentation/cubits/wake_word_service/wake_word_service_state.dart

import '../../../../interest_profiles/domain/entities/interest_profile_entity.dart';
import '../../../domain/entities/service_status_entity.dart';

abstract class WakeWordServiceState {
  const WakeWordServiceState();
}

class WakeWordServiceInitial extends WakeWordServiceState {
  const WakeWordServiceInitial();
}

class WakeWordServiceLoading extends WakeWordServiceState {
  const WakeWordServiceLoading();
}

class WakeWordServiceLoaded extends WakeWordServiceState {
  final bool isRunning;
  final ServiceStatusEntity? serviceStatus;
  final List<InterestProfileEntity> profiles;
  final String? selectedProfileId;
  final int ttlMinutes;
  final String sosMessage;
  final int trustedContactsCount;
  final bool hasMicrophonePermission;
  final bool hasLocationPermission;
  final bool hasBackgroundLocationPermission;
  final DateTime? serviceEndsAt;
  final String remainingTime;

  const WakeWordServiceLoaded({
    required this.isRunning,
    this.serviceStatus,
    required this.profiles,
    this.selectedProfileId,
    required this.ttlMinutes,
    required this.sosMessage,
    required this.trustedContactsCount,
    required this.hasMicrophonePermission,
    required this.hasLocationPermission,
    required this.hasBackgroundLocationPermission,
    this.serviceEndsAt,
    required this.remainingTime,
  });

  bool get canStartService =>
      hasMicrophonePermission &&
      hasLocationPermission &&
      trustedContactsCount > 0 &&
      selectedProfileId != null &&
      sosMessage.isNotEmpty;

  WakeWordServiceLoaded copyWith({
    bool? isRunning,
    ServiceStatusEntity? serviceStatus,
    List<InterestProfileEntity>? profiles,
    String? selectedProfileId,
    int? ttlMinutes,
    String? sosMessage,
    int? trustedContactsCount,
    bool? hasMicrophonePermission,
    bool? hasLocationPermission,
    bool? hasBackgroundLocationPermission,
    DateTime? serviceEndsAt,
    String? remainingTime,
    bool clearSelectedProfile = false,
  }) {
    return WakeWordServiceLoaded(
      isRunning: isRunning ?? this.isRunning,
      serviceStatus: serviceStatus ?? this.serviceStatus,
      profiles: profiles ?? this.profiles,
      selectedProfileId: clearSelectedProfile
          ? null
          : (selectedProfileId ?? this.selectedProfileId),
      ttlMinutes: ttlMinutes ?? this.ttlMinutes,
      sosMessage: sosMessage ?? this.sosMessage,
      trustedContactsCount: trustedContactsCount ?? this.trustedContactsCount,
      hasMicrophonePermission:
          hasMicrophonePermission ?? this.hasMicrophonePermission,
      hasLocationPermission:
          hasLocationPermission ?? this.hasLocationPermission,
      hasBackgroundLocationPermission:
          hasBackgroundLocationPermission ??
          this.hasBackgroundLocationPermission,
      serviceEndsAt: serviceEndsAt ?? this.serviceEndsAt,
      remainingTime: remainingTime ?? this.remainingTime,
    );
  }
}

class WakeWordServiceError extends WakeWordServiceState {
  final String message;

  const WakeWordServiceError(this.message);
}
