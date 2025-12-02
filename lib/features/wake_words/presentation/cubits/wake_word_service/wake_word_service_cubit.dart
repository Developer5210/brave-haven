import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/native_permission_service.dart';
import '../../../../interest_profiles/domain/usecases/interest_profile_usecases.dart';
import '../../../../profile/domain/usecases/profile_local_usecases.dart';
import '../../../../trusted_contacts/domain/usecases/trusted_contacts_usecases.dart';
import '../../../constants/wake_word_constants.dart';
import '../../../data/models/service_config_model.dart';
import '../../../domain/usecases/native/get_service_status_usecase.dart';
import '../../../domain/usecases/native/start_service_usecase.dart';
import '../../../domain/usecases/native/stop_service_usecase.dart';
import 'wake_word_service_state.dart';

class WakeWordServiceCubit extends Cubit<WakeWordServiceState> {
  final StartServiceUseCase startService;
  final StopServiceUseCase stopService;
  final GetServiceStatusUseCase getServiceStatus;
  final GetAllInterestProfilesUseCase getAllInterestProfiles;
  final GetAllTrustedContactsUseCase getAllTrustedContacts;
  final MyGetUserUC getUser; // 🆕 Added

  Timer? _statusTimer;
  Timer? _countdownTimer;

  WakeWordServiceCubit({
    required this.startService,
    required this.stopService,
    required this.getServiceStatus,
    required this.getAllInterestProfiles,
    required this.getAllTrustedContacts,
    required this.getUser, // 🆕 Added
  }) : super(const WakeWordServiceInitial());

  /// Initialize - load all data
  Future<void> initialize() async {
    emit(const WakeWordServiceLoading());

    // Create initial state with defaults
    var currentState = WakeWordServiceLoaded(
      isRunning: false,
      profiles: [],
      ttlMinutes: WakeWordConstants.defaultTTLMinutes,
      trustedContactsCount: 0,
      shareableContactsCount: 0,
      hasMicrophonePermission: false,
      hasLocationPermission: false,
      hasBackgroundLocationPermission: false,
      remainingTime: '—',
      user: null, // 🆕 Added
    );

    // Load all data sequentially to avoid race conditions
    currentState = await _loadUser(currentState); // 🆕 Load user first
    currentState = await _loadPermissions(currentState);
    currentState = await _loadTrustedContactsCount(currentState);
    currentState = await _loadProfiles(currentState);
    currentState = await _loadServiceStatus(currentState);

    emit(currentState);
    _startStatusPolling();
  }

  /// 🆕 Load user
  Future<WakeWordServiceLoaded> _loadUser(WakeWordServiceLoaded state) async {
    final result = await getUser(param: null);

    return result.fold(
      (failure) => state, // User not found, keep null
      (user) => state.copyWith(user: user),
    );
  }

  /// Load permissions
  Future<WakeWordServiceLoaded> _loadPermissions(
    WakeWordServiceLoaded state,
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

  /// Load trusted contacts count
  Future<WakeWordServiceLoaded> _loadTrustedContactsCount(
    WakeWordServiceLoaded state,
  ) async {
    final result = await getAllTrustedContacts(param: null);

    return result.fold((failure) => state, (contacts) {
      final totalCount = contacts.length;
      final shareableCount = contacts.where((c) => c.shareable).length;

      return state.copyWith(
        trustedContactsCount: totalCount,
        shareableContactsCount: shareableCount,
      );
    });
  }

  /// Load interest profiles
  Future<WakeWordServiceLoaded> _loadProfiles(
    WakeWordServiceLoaded state,
  ) async {
    final result = await getAllInterestProfiles(param: null);

    return result.fold(
      (failure) => state,
      (profiles) => state.copyWith(profiles: profiles),
    );
  }

  /// Load service status from native
  Future<WakeWordServiceLoaded> _loadServiceStatus(
    WakeWordServiceLoaded state,
  ) async {
    final result = await getServiceStatus(param: null);

    return result.fold(
      (failure) {
        // Service not running, keep current state
        return state.copyWith(
          isRunning: false,
          serviceStatus: null,
          serviceEndsAt: null,
          remainingTime: '—',
        );
      },
      (status) {
        final endsAt = DateTime.fromMillisecondsSinceEpoch(status.endsAt);

        if (status.running) {
          _startCountdownTimer();
        } else {
          _stopCountdownTimer();
        }

        return state.copyWith(
          isRunning: status.running,
          serviceStatus: status,
          selectedProfileId: status.profileId,
          ttlMinutes: status.ttlMinutes,
          serviceEndsAt: endsAt,
        );
      },
    );
  }

  /// Check all required permissions
  Future<void> _checkPermissions() async {
    final currentState = state;
    if (currentState is! WakeWordServiceLoaded) return;

    final updatedState = await _loadPermissions(currentState);
    emit(updatedState);
  }

  /// Request all permissions
  Future<void> requestPermissions() async {
    // Microphone
    final micGranted = await PermissionService.requestMicrophonePermission();
    if (!micGranted) {
      emit(const WakeWordServiceError('Microphone permission is required'));
      await _checkPermissions();
      return;
    }

    // Speech (for iOS/wake word detection)
    final speechGranted = await PermissionService.requestSpeechPermission();
    if (!speechGranted) {
      emit(
        const WakeWordServiceError('Speech recognition permission is required'),
      );
      await _checkPermissions();
      return;
    }

    // Location When In Use
    final locGranted =
        await PermissionService.requestLocationWhenInUsePermission();
    if (!locGranted) {
      emit(const WakeWordServiceError('Location permission is required'));
      await _checkPermissions();
      return;
    }

    // Background location (optional but recommended)
    await PermissionService.requestLocationAlwaysPermission();

    await _checkPermissions();
  }

  /// Update selected profile
  void updateSelectedProfile(String? profileId) {
    final currentState = state;
    if (currentState is WakeWordServiceLoaded) {
      emit(currentState.copyWith(selectedProfileId: profileId));
    }
  }

  /// Update TTL minutes
  void updateTTL(int minutes) {
    final currentState = state;
    if (currentState is WakeWordServiceLoaded) {
      emit(currentState.copyWith(ttlMinutes: minutes));
    }
  }

  /// Toggle service (start/stop)
  Future<void> toggleService() async {
    final currentState = state;
    if (currentState is! WakeWordServiceLoaded) return;

    if (currentState.isRunning) {
      // Stop service
      await _stopService();
    } else {
      // Start service
      await _startService();
    }
  }

  /// Start the wake word service
  Future<void> _startService() async {
    final currentState = state;
    if (currentState is! WakeWordServiceLoaded) return;

    // 🆕 Validate user first
    if (currentState.user == null) {
      emit(
        const WakeWordServiceError(
          '👤 No user profile found. Please set up your profile first',
        ),
      );
      emit(currentState);
      return;
    }

    if (currentState.user!.name.isEmpty) {
      emit(
        const WakeWordServiceError(
          '👤 User profile incomplete. Please add your name first',
        ),
      );
      emit(currentState);
      return;
    }

    // Validate permissions
    if (!currentState.hasMicrophonePermission) {
      emit(const WakeWordServiceError('🎤 Microphone permission required'));
      emit(currentState);
      return;
    }

    if (!currentState.hasLocationPermission) {
      emit(const WakeWordServiceError('📍 Location permission required'));
      emit(currentState);
      return;
    }

    if (currentState.shareableContactsCount <= 0) {
      emit(
        const WakeWordServiceError(
          '👥 Please add at least one shareable trusted contact',
        ),
      );
      emit(currentState);
      return;
    }

    if (currentState.selectedProfileId == null) {
      emit(const WakeWordServiceError('👤 Please select an interest profile'));
      emit(currentState);
      return;
    }

    // 🆕 Create config with user data
    final config = ServiceConfigModel(
      ttlMinutes: currentState.ttlMinutes,
      profileId: currentState.selectedProfileId,
      userId: currentState.user!.id,
      userName: currentState.user!.name,
      userEmail: currentState.user!.email,
      userPhone: currentState.user!.phoneNumber,
    );

    final error = await startService(param: config);

    if (error != null) {
      emit(WakeWordServiceError(error.message));
      emit(currentState);
    } else {
      // Reload status after starting
      final updatedState = await _loadServiceStatus(currentState);
      emit(updatedState);
    }
  }

  /// Stop the wake word service
  Future<void> _stopService() async {
    final currentState = state;
    if (currentState is! WakeWordServiceLoaded) return;

    final error = await stopService(param: null);

    if (error != null) {
      emit(WakeWordServiceError(error.message));
      emit(currentState);
    } else {
      _stopCountdownTimer();
      final updatedState = await _loadServiceStatus(currentState);
      emit(updatedState);
    }
  }

  /// Start polling service status
  void _startStatusPolling() {
    _statusTimer?.cancel();
    _statusTimer = Timer.periodic(const Duration(seconds: 5), (_) async {
      final currentState = state;
      if (currentState is WakeWordServiceLoaded) {
        final updatedState = await _loadServiceStatus(currentState);
        emit(updatedState);
      }
    });
  }

  /// Start countdown timer
  void _startCountdownTimer() {
    _stopCountdownTimer();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _updateRemainingTime();
    });
  }

  /// Stop countdown timer
  void _stopCountdownTimer() {
    _countdownTimer?.cancel();
    _countdownTimer = null;
  }

  /// Update remaining time display
  void _updateRemainingTime() {
    final currentState = state;
    if (currentState is! WakeWordServiceLoaded) return;

    if (currentState.serviceEndsAt == null) {
      emit(currentState.copyWith(remainingTime: '—'));
      return;
    }

    final now = DateTime.now();
    final endsAt = currentState.serviceEndsAt!;

    if (now.isAfter(endsAt)) {
      emit(currentState.copyWith(isRunning: false, remainingTime: 'Expired'));
      _stopCountdownTimer();
      return;
    }

    final diff = endsAt.difference(now);
    final hours = diff.inHours;
    final minutes = diff.inMinutes.remainder(60);
    final seconds = diff.inSeconds.remainder(60);

    final timeString = hours > 0
        ? '${hours}h ${minutes}m ${seconds}s'
        : '${minutes}m ${seconds}s';

    emit(currentState.copyWith(remainingTime: timeString));
  }

  @override
  Future<void> close() {
    _statusTimer?.cancel();
    _countdownTimer?.cancel();
    return super.close();
  }
}
