// lib/features/safety_module/presentation/cubits/safety_service_settings/safety_service_settings_cubit.dart

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/native_permission_service.dart';
import '../../../interest_profiles/domain/usecases/interest_profile_usecases.dart';
import '../../../profile/domain/usecases/profile_local_usecases.dart';
import '../../../trusted_contacts/domain/usecases/trusted_contacts_usecases.dart';
import '../../domain/usecases/safety_words_and_services_usecases.dart';
import 'safety_service_settings_state.dart';

class SafetyServiceSettingsCubit extends Cubit<SafetyServiceSettingsState> {
  final MyGetUserUC getUser;
  final GetAllSafetyWordsUseCase getAllSafetyWords;
  final GetAllTrustedContactsUseCase getAllTrustedContacts;
  final GetAllInterestProfilesUseCase getAllInterestProfiles;

  SafetyServiceSettingsCubit({
    required this.getUser,
    required this.getAllSafetyWords,
    required this.getAllTrustedContacts,
    required this.getAllInterestProfiles,
  }) : super(const SafetyServiceSettingsInitial());

  /// Initialize and load all data
  Future<void> initialize() async {
    emit(const SafetyServiceSettingsLoading());

    // Create initial state
    var currentState = SafetyServiceSettingsLoaded(
      userProfileComplete: false,
      userName: null,
      userEmail: null,
      userPhone: null,
      hasMicrophonePermission: false,
      hasLocationPermission: false,
      hasBackgroundLocationPermission: false,
      safetyWordsCount: 0,
      shareableContactsCount: 0,
      interestProfilesCount: 0,
    );

    // Load all data sequentially
    currentState = await _loadUser(currentState);
    currentState = await _loadPermissions(currentState);
    currentState = await _loadWakeWords(currentState);
    currentState = await _loadContacts(currentState);
    currentState = await _loadProfiles(currentState);

    emit(currentState);
  }

  /// Load user profile
  Future<SafetyServiceSettingsLoaded> _loadUser(
    SafetyServiceSettingsLoaded state,
  ) async {
    final result = await getUser(param: null);

    return result.fold(
      (failure) => state,
      (user) => state.copyWith(
        userProfileComplete: user.name.isNotEmpty,
        userName: user.name,
        userEmail: user.email,
        userPhone: user.phoneNumber,
      ),
    );
  }

  /// Load permissions status
  Future<SafetyServiceSettingsLoaded> _loadPermissions(
    SafetyServiceSettingsLoaded state,
  ) async {
    final mic = await PermissionService.checkMicrophonePermission();
    final loc = await PermissionService.checkLocationWhenInUsePermission();
    final locAlways = await PermissionService.checkLocationAlwaysPermission();

    return state.copyWith(
      hasMicrophonePermission: mic,
      hasLocationPermission: loc,
      hasBackgroundLocationPermission: locAlways,
    );
  }

  /// Load wake words count
  Future<SafetyServiceSettingsLoaded> _loadWakeWords(
    SafetyServiceSettingsLoaded state,
  ) async {
    final result = await getAllSafetyWords(param: null);

    return result.fold(
      (failure) => state,
      (words) => state.copyWith(wakeWordsCount: words.length),
    );
  }

  /// Load shareable contacts count
  Future<SafetyServiceSettingsLoaded> _loadContacts(
    SafetyServiceSettingsLoaded state,
  ) async {
    final result = await getAllTrustedContacts(param: null);

    return result.fold((failure) => state, (contacts) {
      final shareableCount = contacts.where((c) => c.shareable).length;
      return state.copyWith(shareableContactsCount: shareableCount);
    });
  }

  /// Load interest profiles count
  Future<SafetyServiceSettingsLoaded> _loadProfiles(
    SafetyServiceSettingsLoaded state,
  ) async {
    final result = await getAllInterestProfiles(param: null);

    return result.fold(
      (failure) => state,
      (profiles) => state.copyWith(interestProfilesCount: profiles.length),
    );
  }

  /// Request all permissions
  Future<void> requestAllPermissions() async {
    final currentState = state;
    if (currentState is! SafetyServiceSettingsLoaded) return;

    // Request microphone
    final micGranted = await PermissionService.requestMicrophonePermission();

    // Request speech (for iOS)
    final speechGranted = await PermissionService.requestSpeechPermission();

    // Request location
    final locGranted =
        await PermissionService.requestLocationWhenInUsePermission();

    // Request background location
    await PermissionService.requestLocationAlwaysPermission();

    // Reload permissions
    await initialize();
  }

  /// Refresh data (called when returning from other screens)
  Future<void> refresh() async {
    await initialize();
  }
}
