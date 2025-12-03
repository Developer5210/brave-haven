//
import '../../../interest_profiles/domain/entities/interest_profile_entity.dart';
import '../../../profile/domain/entities/profile_entity.dart';
import '../../domain/entities/recording_status_entity.dart';

abstract class ServiceControlState {
  const ServiceControlState();
}

class ServiceControlInitial extends ServiceControlState {
  const ServiceControlInitial();
}

class ServiceControlLoading extends ServiceControlState {
  const ServiceControlLoading();
}

class ServiceControlNotReady extends ServiceControlState {
  final List<String> missingRequirements;

  const ServiceControlNotReady({required this.missingRequirements});
}

class ServiceControlReady extends ServiceControlState {
  final List<InterestProfileEntity> profiles;
  final String? selectedProfileId;
  final int ttlMinutes;
  final MyUserEntity? user;

  const ServiceControlReady({
    required this.profiles,
    this.selectedProfileId,
    required this.ttlMinutes,
    this.user,
  });

  ServiceControlReady copyWith({
    List<InterestProfileEntity>? profiles,
    String? selectedProfileId,
    int? ttlMinutes,
    MyUserEntity? user,
  }) {
    return ServiceControlReady(
      profiles: profiles ?? this.profiles,
      selectedProfileId: selectedProfileId ?? this.selectedProfileId,
      ttlMinutes: ttlMinutes ?? this.ttlMinutes,
      user: user ?? this.user,
    );
  }
}

class ServiceControlRunning extends ServiceControlState {
  final String profileId;
  final String profileName;
  final int ttlMinutes;
  final DateTime serviceEndsAt;
  final String remainingTime;
  final RecordingStatusEntity? recordingStatus;
  final String? recordingElapsedTime;

  const ServiceControlRunning({
    required this.profileId,
    required this.profileName,
    required this.ttlMinutes,
    required this.serviceEndsAt,
    required this.remainingTime,
    this.recordingStatus,
    this.recordingElapsedTime,
  });

  ServiceControlRunning copyWith({
    String? profileId,
    String? profileName,
    int? ttlMinutes,
    DateTime? serviceEndsAt,
    String? remainingTime,
    RecordingStatusEntity? recordingStatus,
    String? recordingElapsedTime,
    bool clearRecording = false,
  }) {
    return ServiceControlRunning(
      profileId: profileId ?? this.profileId,
      profileName: profileName ?? this.profileName,
      ttlMinutes: ttlMinutes ?? this.ttlMinutes,
      serviceEndsAt: serviceEndsAt ?? this.serviceEndsAt,
      remainingTime: remainingTime ?? this.remainingTime,
      recordingStatus: clearRecording
          ? null
          : (recordingStatus ?? this.recordingStatus),

      recordingElapsedTime: clearRecording
          ? null
          : (recordingElapsedTime ?? this.recordingElapsedTime),
    );
  }
}

class ServiceControlError extends ServiceControlState {
  final String message;

  const ServiceControlError(this.message);
}
