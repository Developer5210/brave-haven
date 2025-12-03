// lib/features/safety_module/presentation/cubits/safety_service_settings/safety_service_settings_state.dart

import 'package:equatable/equatable.dart';

abstract class SafetyServiceSettingsState extends Equatable {
  const SafetyServiceSettingsState();

  @override
  List<Object?> get props => [];
}

class SafetyServiceSettingsInitial extends SafetyServiceSettingsState {
  const SafetyServiceSettingsInitial();
}

class SafetyServiceSettingsLoading extends SafetyServiceSettingsState {
  const SafetyServiceSettingsLoading();
}

class SafetyServiceSettingsLoaded extends SafetyServiceSettingsState {
  final bool userProfileComplete;
  final String? userName;
  final String? userEmail;
  final String? userPhone;

  final bool hasMicrophonePermission;
  final bool hasLocationPermission;
  final bool hasBackgroundLocationPermission;

  final int safetyWordsCount;
  final int shareableContactsCount;
  final int interestProfilesCount;

  const SafetyServiceSettingsLoaded({
    required this.userProfileComplete,
    this.userName,
    this.userEmail,
    this.userPhone,
    required this.hasMicrophonePermission,
    required this.hasLocationPermission,
    required this.hasBackgroundLocationPermission,
    required this.safetyWordsCount,
    required this.shareableContactsCount,
    required this.interestProfilesCount,
  });

  bool get allPermissionsGranted =>
      hasMicrophonePermission && hasLocationPermission;

  bool get allRequirementsMet =>
      userProfileComplete &&
      allPermissionsGranted &&
      safetyWordsCount > 0 &&
      shareableContactsCount > 0 &&
      interestProfilesCount > 0;

  @override
  List<Object?> get props => [
    userProfileComplete,
    userName,
    userEmail,
    userPhone,
    hasMicrophonePermission,
    hasLocationPermission,
    hasBackgroundLocationPermission,
    safetyWordsCount,
    shareableContactsCount,
    interestProfilesCount,
  ];

  SafetyServiceSettingsLoaded copyWith({
    bool? userProfileComplete,
    String? userName,
    String? userEmail,
    String? userPhone,
    bool? hasMicrophonePermission,
    bool? hasLocationPermission,
    bool? hasBackgroundLocationPermission,
    int? wakeWordsCount,
    int? shareableContactsCount,
    int? interestProfilesCount,
  }) {
    return SafetyServiceSettingsLoaded(
      userProfileComplete: userProfileComplete ?? this.userProfileComplete,
      userName: userName ?? this.userName,
      userEmail: userEmail ?? this.userEmail,
      userPhone: userPhone ?? this.userPhone,
      hasMicrophonePermission:
          hasMicrophonePermission ?? this.hasMicrophonePermission,
      hasLocationPermission:
          hasLocationPermission ?? this.hasLocationPermission,
      hasBackgroundLocationPermission:
          hasBackgroundLocationPermission ??
          this.hasBackgroundLocationPermission,
      safetyWordsCount: wakeWordsCount ?? this.safetyWordsCount,
      shareableContactsCount:
          shareableContactsCount ?? this.shareableContactsCount,
      interestProfilesCount:
          interestProfilesCount ?? this.interestProfilesCount,
    );
  }
}

class SafetyServiceSettingsError extends SafetyServiceSettingsState {
  final String message;

  const SafetyServiceSettingsError(this.message);

  @override
  List<Object?> get props => [message];
}
