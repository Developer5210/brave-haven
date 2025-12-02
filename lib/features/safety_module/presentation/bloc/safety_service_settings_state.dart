// lib/features/safety_module/presentation/cubits/safety_service_settings/safety_service_settings_state.dart

abstract class SafetyServiceSettingsState {
  const SafetyServiceSettingsState();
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

  final int wakeWordsCount;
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
    required this.wakeWordsCount,
    required this.shareableContactsCount,
    required this.interestProfilesCount,
  });

  bool get allPermissionsGranted =>
      hasMicrophonePermission && hasLocationPermission;

  bool get allRequirementsMet =>
      userProfileComplete &&
      allPermissionsGranted &&
      wakeWordsCount > 0 &&
      shareableContactsCount > 0 &&
      interestProfilesCount > 0;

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
      wakeWordsCount: wakeWordsCount ?? this.wakeWordsCount,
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
}
