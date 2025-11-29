// lib/features/wake_words/presentation/cubits/wake_word_service/wake_word_service_cubit.dart

import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/native_permission_service.dart';
import '../../../../interest_profiles/domain/usecases/interest_profile_usecases.dart';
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

  Timer? _statusTimer;
  Timer? _countdownTimer;

  WakeWordServiceCubit({
    required this.startService,
    required this.stopService,
    required this.getServiceStatus,
    required this.getAllInterestProfiles,
    required this.getAllTrustedContacts,
  }) : super(const WakeWordServiceInitial());

  /// Initialize - load all data
  Future<void> initialize() async {
    emit(const WakeWordServiceLoading());

    // Create initial state with defaults
    var currentState = WakeWordServiceLoaded(
      isRunning: false,
      profiles: [],
      ttlMinutes: WakeWordConstants.defaultTTLMinutes,
      sosMessage: WakeWordConstants.defaultSosMessage,
      trustedContactsCount: 0,
      hasMicrophonePermission: false,
      hasLocationPermission: false,
      hasBackgroundLocationPermission: false,
      remainingTime: '—',
    );

    // Load all data sequentially to avoid race conditions
    currentState = await _loadPermissions(currentState);
    currentState = await _loadTrustedContactsCount(currentState);
    currentState = await _loadProfiles(currentState);
    currentState = await _loadServiceStatus(currentState);

    emit(currentState);
    _startStatusPolling();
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

    final count = result.fold((failure) => 0, (contacts) => contacts.length);

    return state.copyWith(trustedContactsCount: count);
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
      emit(const WakeWordServiceError('Speech recognition permission is required'));
      await _checkPermissions();
      return;
    }

    // Location When In Use
    final locGranted = await PermissionService.requestLocationWhenInUsePermission();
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

  /// Update SOS message
  void updateSosMessage(String message) {
    final currentState = state;
    if (currentState is WakeWordServiceLoaded) {
      emit(currentState.copyWith(sosMessage: message));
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

    // Validate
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

    if (currentState.trustedContactsCount <= 0) {
      emit(
        const WakeWordServiceError(
          '👥 Please add at least one trusted contact',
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

    if (currentState.sosMessage.trim().isEmpty) {
      emit(const WakeWordServiceError('💬 Please enter an SOS message'));
      emit(currentState);
      return;
    }

    final config = ServiceConfigModel(
      ttlMinutes: currentState.ttlMinutes,
      profileId: currentState.selectedProfileId,
      message: currentState.sosMessage,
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
