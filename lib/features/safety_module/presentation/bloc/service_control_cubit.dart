// lib/features/safety_module/presentation/cubits/service_control/service_control_cubit.dart

import 'dart:async';

import 'package:app/core/usecases/usecase.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../interest_profiles/domain/usecases/interest_profile_usecases.dart';
import '../../../profile/domain/usecases/profile_local_usecases.dart';
import '../../../wake_words/data/models/service_config_model.dart';
import '../../../wake_words/domain/usecases/wake_word_native_usecases.dart';
import '../../constants/safety_constants.dart';
import '../../domain/usecases/validate_service_requirements_usecase.dart';
import 'service_control_state.dart';

class ServiceControlCubit extends Cubit<ServiceControlState> {
  final ValidateServiceRequirementsUseCase validateRequirements;
  final GetAllInterestProfilesUseCase getAllInterestProfiles;
  final StartServiceUseCase startService;
  final StopServiceUseCase stopService;
  final GetServiceStatusUseCase getServiceStatus;
  final GetRecordingStatusUseCase getRecordingStatus;
  final SaveRecordingUseCase saveRecording;
  final MyGetUserUC getUser;

  Timer? _statusTimer;
  Timer? _countdownTimer;
  Timer? _recordingTimer;

  ServiceControlCubit({
    required this.validateRequirements,
    required this.getAllInterestProfiles,
    required this.startService,
    required this.stopService,
    required this.getServiceStatus,
    required this.getRecordingStatus,
    required this.saveRecording,
    required this.getUser,
  }) : super(const ServiceControlInitial());

  /// Initialize - check requirements and load data
  Future<void> initialize() async {
    emit(const ServiceControlLoading());

    // Check requirements first
    final requirementsResult = await validateRequirements(param: NoParams());

    await requirementsResult.fold(
      (failure) async {
        emit(ServiceControlError(failure.message));
      },
      (result) async {
        if (!result.isReady) {
          // Requirements not met
          emit(
            ServiceControlNotReady(
              missingRequirements: result.missingRequirements,
            ),
          );
        } else {
          // Requirements met - load profiles and check service status
          final profilesResult = await getAllInterestProfiles(param: null);
          final userResult = await getUser(param: null);

          await profilesResult.fold(
            (failure) async {
              emit(ServiceControlError(failure.message));
            },
            (profiles) async {
              // Check if service is already running
              final statusResult = await getServiceStatus(param: null);

              await statusResult.fold(
                (failure) async {
                  // Service not running - show ready state
                  emit(
                    ServiceControlReady(
                      profiles: profiles,
                      selectedProfileId: profiles.isNotEmpty
                          ? profiles.first.profileId
                          : null,
                      ttlMinutes: SafetyConstants.defaultTTLMinutes,
                      user: userResult.getOrElse(
                        () => throw StateError('No user'),
                      ),
                    ),
                  );
                },
                (status) async {
                  if (status.running) {
                    // Service is running
                    final endsAt = DateTime.fromMillisecondsSinceEpoch(
                      status.endsAt,
                    );

                    emit(
                      ServiceControlRunning(
                        profileId: status.profileId,
                        profileName: status.profileName,
                        ttlMinutes: status.ttlMinutes,
                        serviceEndsAt: endsAt,
                        remainingTime: _calculateRemainingTime(endsAt),
                        recordingStatus: null,
                        recordingElapsedTime: null,
                      ),
                    );

                    _startStatusPolling();
                    _startCountdownTimer();
                    _startRecordingPolling();
                  } else {
                    // Service stopped - show ready state
                    emit(
                      ServiceControlReady(
                        profiles: profiles,
                        selectedProfileId: profiles.isNotEmpty
                            ? profiles.first.profileId
                            : null,
                        ttlMinutes: SafetyConstants.defaultTTLMinutes,
                        user: userResult.getOrElse(
                          () => throw StateError('No user'),
                        ),
                      ),
                    );
                  }
                },
              );
            },
          );
        }
      },
    );
  }

  /// Update selected profile
  void updateSelectedProfile(String? profileId) {
    final currentState = state;
    if (currentState is ServiceControlReady) {
      emit(currentState.copyWith(selectedProfileId: profileId));
    }
  }

  /// Update TTL minutes
  void updateTTL(int minutes) {
    final currentState = state;
    if (currentState is ServiceControlReady) {
      emit(currentState.copyWith(ttlMinutes: minutes));
    }
  }

  /// Start the service
  Future<void> startServiceAction() async {
    final currentState = state;
    if (currentState is! ServiceControlReady) return;

    if (currentState.selectedProfileId == null) {
      emit(const ServiceControlError('Please select an interest profile'));
      await initialize();
      return;
    }

    if (currentState.user == null) {
      emit(const ServiceControlError('User profile not found'));
      await initialize();
      return;
    }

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
      emit(ServiceControlError(error.message));
      await initialize();
    } else {
      // Reload to get running state
      await initialize();
    }
  }

  /// Stop the service
  Future<void> stopServiceAction() async {
    final error = await stopService(param: null);

    if (error != null) {
      emit(ServiceControlError(error.message));
    }

    _stopCountdownTimer();
    _stopStatusPolling();
    _stopRecordingPolling();

    // Reload to get ready state
    await initialize();
  }

  /// ⭐ NEW: Save current recording
  Future<void> saveCurrentRecording() async {
    final currentState = state;
    if (currentState is! ServiceControlRunning) return;

    final error = await saveRecording(param: NoParams());

    if (error != null) {
      emit(ServiceControlError(error.message));
      // Restore state
      emit(currentState);
    } else {
      // Clear recording from state
      emit(currentState.copyWith(clearRecording: true));
    }
  }

  /// Start polling service status
  void _startStatusPolling() {
    _statusTimer?.cancel();
    _statusTimer = Timer.periodic(const Duration(seconds: 5), (_) async {
      final currentState = state;
      if (currentState is ServiceControlRunning) {
        final statusResult = await getServiceStatus(param: null);

        statusResult.fold(
          (failure) {
            // Service stopped or error
            initialize();
          },
          (status) {
            if (!status.running) {
              initialize();
            }
          },
        );
      }
    });
  }

  /// Stop polling
  void _stopStatusPolling() {
    _statusTimer?.cancel();
    _statusTimer = null;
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

  /// ⭐ NEW: Start recording status polling (every 1 second)
  void _startRecordingPolling() {
    _stopRecordingPolling();
    _recordingTimer = Timer.periodic(const Duration(seconds: 1), (_) async {
      await _updateRecordingStatus();
    });
  }

  /// ⭐ NEW: Stop recording polling
  void _stopRecordingPolling() {
    _recordingTimer?.cancel();
    _recordingTimer = null;
  }

  /// ⭐ NEW: Update recording status
  Future<void> _updateRecordingStatus() async {
    final currentState = state;
    if (currentState is! ServiceControlRunning) return;

    final result = await getRecordingStatus(param: null);

    result.fold(
      (failure) {
        // No recording or error - clear recording
        if (currentState.recordingStatus != null) {
          emit(currentState.copyWith(clearRecording: true));
        }
      },
      (status) {
        if (status.active) {
          // Update recording status
          final elapsedTime = _formatRecordingTime(status.elapsedMs);
          emit(
            currentState.copyWith(
              recordingStatus: status,
              recordingElapsedTime: elapsedTime,
            ),
          );
        } else {
          // Recording stopped - clear from state
          if (currentState.recordingStatus != null) {
            emit(currentState.copyWith(clearRecording: true));
          }
        }
      },
    );
  }

  /// Update remaining time display
  void _updateRemainingTime() {
    final currentState = state;
    if (currentState is! ServiceControlRunning) return;

    final now = DateTime.now();
    final endsAt = currentState.serviceEndsAt;

    if (now.isAfter(endsAt)) {
      // Service expired
      _stopCountdownTimer();
      _stopRecordingPolling();
      initialize();
      return;
    }

    final timeString = _calculateRemainingTime(endsAt);
    emit(currentState.copyWith(remainingTime: timeString));
  }

  /// Calculate remaining time string
  String _calculateRemainingTime(DateTime endsAt) {
    final now = DateTime.now();
    if (now.isAfter(endsAt)) return 'Expired';

    final diff = endsAt.difference(now);
    final hours = diff.inHours;
    final minutes = diff.inMinutes.remainder(60);
    final seconds = diff.inSeconds.remainder(60);

    if (hours > 0) {
      return '${hours}h ${minutes}m ${seconds}s';
    }
    return '${minutes}m ${seconds}s';
  }

  /// ⭐ NEW: Format recording elapsed time
  String _formatRecordingTime(int milliseconds) {
    final totalSeconds = milliseconds ~/ 1000;
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;

    if (hours > 0) {
      return '${hours.toString().padLeft(1, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(1, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Future<void> close() {
    _statusTimer?.cancel();
    _countdownTimer?.cancel();
    _recordingTimer?.cancel();
    return super.close();
  }
}
