import '../../../../interest_profiles/domain/entities/interest_profile_entity.dart';
import '../../../../profile/domain/entities/profile_entity.dart';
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
  final int trustedContactsCount;
  final int shareableContactsCount;
  final bool hasMicrophonePermission;
  final bool hasLocationPermission;
  final bool hasBackgroundLocationPermission;
  final DateTime? serviceEndsAt;
  final String remainingTime;
  final MyUserEntity? user; // 🆕 Added user

  const WakeWordServiceLoaded({
    required this.isRunning,
    this.serviceStatus,
    required this.profiles,
    this.selectedProfileId,
    required this.ttlMinutes,
    required this.trustedContactsCount,
    required this.shareableContactsCount,
    required this.hasMicrophonePermission,
    required this.hasLocationPermission,
    required this.hasBackgroundLocationPermission,
    this.serviceEndsAt,
    required this.remainingTime,
    this.user, // 🆕 Added user
  });

  bool get canStartService =>
      hasMicrophonePermission &&
      hasLocationPermission &&
      shareableContactsCount > 0 &&
      selectedProfileId != null &&
      user != null && // 🆕 User must exist
      user!.name.isNotEmpty; // 🆕 User must have name

  WakeWordServiceLoaded copyWith({
    bool? isRunning,
    ServiceStatusEntity? serviceStatus,
    List<InterestProfileEntity>? profiles,
    String? selectedProfileId,
    int? ttlMinutes,
    int? trustedContactsCount,
    int? shareableContactsCount,
    bool? hasMicrophonePermission,
    bool? hasLocationPermission,
    bool? hasBackgroundLocationPermission,
    DateTime? serviceEndsAt,
    String? remainingTime,
    MyUserEntity? user, // 🆕 Added user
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
      trustedContactsCount: trustedContactsCount ?? this.trustedContactsCount,
      shareableContactsCount:
          shareableContactsCount ?? this.shareableContactsCount,
      hasMicrophonePermission:
          hasMicrophonePermission ?? this.hasMicrophonePermission,
      hasLocationPermission:
          hasLocationPermission ?? this.hasLocationPermission,
      hasBackgroundLocationPermission:
          hasBackgroundLocationPermission ??
          this.hasBackgroundLocationPermission,
      serviceEndsAt: serviceEndsAt ?? this.serviceEndsAt,
      remainingTime: remainingTime ?? this.remainingTime,
      user: user ?? this.user, // 🆕 Added user
    );
  }
}

class WakeWordServiceError extends WakeWordServiceState {
  final String message;

  const WakeWordServiceError(this.message);
}
