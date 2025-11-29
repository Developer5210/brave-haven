// lib/features/wake_words/presentation/cubits/wake_word_recorder/wake_word_recorder_cubit.dart

import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../../../../core/native_permission_service.dart';
import '../../../data/models/wake_word_model.dart';
import '../../../domain/usecases/local/save_wake_word_usecase.dart';
import '../../../domain/usecases/native/check_model_ready_usecase.dart';
import '../../../domain/usecases/native/record_and_recognize_usecase.dart';
import 'wake_word_recorder_state.dart';

class WakeWordRecorderCubit extends Cubit<WakeWordRecorderState> {
  final RecordAndRecognizeUseCase recordAndRecognize;
  final SaveWakeWordUseCase saveWakeWord;
  final CheckModelReadyUseCase checkModelReady;

  WakeWordRecorderCubit({
    required this.recordAndRecognize,
    required this.saveWakeWord,
    required this.checkModelReady,
  }) : super(const WakeWordRecorderInitial());

  String _currentCategory = 'sos';
  String? _recognizedText;
  String? _audioPath;

  /// Check if the ML model is ready
  Future<void> checkModel() async {
    emit(const WakeWordRecorderCheckingModel());

    final isReady = await checkModelReady(param: null);

    emit(WakeWordRecorderModelReady(isReady: isReady));
  }

  /// Update the selected category
  void updateCategory(String category) {
    _currentCategory = category;
  }

  /// Start the recording process
  Future<void> startRecording() async {
    print('\n========== 🎙️ START RECORDING ==========');

    // Step 1: Check if model is ready
    print('STEP 1: Checking model readiness...');
    final modelReady = await checkModelReady(param: null);

    if (!modelReady) {
      print('❌ Model not ready');
      emit(const WakeWordRecorderError('Model is loading. Please wait…'));
      return;
    }
    print('✅ Model is ready');

    // Step 2: Check microphone permission
    print('\nSTEP 2: Checking microphone permission...');
    bool hasMicPermission = false;
    bool hasSpeechPermission = false;

    try {
      hasMicPermission = await PermissionService.checkMicrophonePermission();
      hasSpeechPermission = await PermissionService.checkSpeechPermission();
      print('Microphone permission: $hasMicPermission');
      print('Speech permission: $hasSpeechPermission');
    } catch (e) {
      print('❌ Error checking permission: $e');
      emit(WakeWordRecorderError('Error checking permission: $e'));
      return;
    }

    // Step 3: Request permission if needed
    if (!hasMicPermission || !hasSpeechPermission) {
      print('\nSTEP 3: Requesting permissions...');

      try {
        if (!hasMicPermission) {
          hasMicPermission =
              await PermissionService.requestMicrophonePermission();
          print('After microphone request: $hasMicPermission');
        }

        if (!hasSpeechPermission) {
          hasSpeechPermission =
              await PermissionService.requestSpeechPermission();
          print('After speech request: $hasSpeechPermission');
        }

        if (!hasMicPermission || !hasSpeechPermission) {
          print('❌ Permissions denied');
          emit(
            const WakeWordRecorderError(
              'Microphone and speech permissions are required',
            ),
          );
          return;
        }
      } catch (e) {
        print('❌ Error requesting permission: $e');
        emit(WakeWordRecorderError('Error requesting permission: $e'));
        return;
      }
    }
    print('✅ All permissions granted');

    // Step 4: Start recording with countdown
    print('\nSTEP 4: Starting recording...');
    _recognizedText = null;
    _audioPath = null;

    // Start native recording in background
    print('Calling native recordAndRecognize...');
    final recordingFuture = recordAndRecognize(param: null);

    // Show countdown
    for (int i = 3; i >= 1; i--) {
      print('Countdown: $i');
      emit(WakeWordRecorderRecording(category: _currentCategory, countdown: i));
      await Future.delayed(const Duration(seconds: 1));
    }

    // Step 5: Processing phase
    print('\nSTEP 5: Processing...');
    emit(WakeWordRecorderProcessing(category: _currentCategory));

    // Step 6: Await recording result
    print('\nSTEP 6: Awaiting result...');
    final result = await recordingFuture;

    result.fold(
      (failure) {
        print('❌ Recording failed: ${failure.message}');
        emit(WakeWordRecorderError(failure.message));
        reset();
      },
      (entity) {
        print('✅ Recording successful');
        print('Text: ${entity.text}');
        print('Audio path: ${entity.audioPath}');

        _recognizedText = entity.text;
        _audioPath = entity.audioPath;

        if (entity.text.isEmpty) {
          print('⚠️ No speech detected');
          emit(const WakeWordRecorderError('No speech detected. Try again.'));
          reset();
        } else {
          emit(
            WakeWordRecorderDone(
              category: _currentCategory,
              recognizedText: entity.text,
              audioPath: entity.audioPath,
            ),
          );
        }
      },
    );

    print('========== ✅ RECORDING COMPLETED ==========\n');
  }

  /// Save the recorded wake word
  Future<void> save(String userId) async {
    final text = _recognizedText?.trim() ?? '';
    final path = _audioPath?.trim() ?? '';

    if (text.isEmpty || path.isEmpty) {
      emit(const WakeWordRecorderError('Nothing to save'));
      return;
    }

    if (!await File(path).exists()) {
      emit(const WakeWordRecorderError('Audio file missing on disk'));
      return;
    }

    emit(const WakeWordRecorderSaving());

    final model = WakeWordModel(
      userId: userId,
      wakeWordId: const Uuid().v4(),
      text: text,
      audioPath: path,
      audioUrl: null,
      category: _currentCategory.toLowerCase(),
      lastModifiedAt: DateTime.now(),
      isSynced: false,
      syncError: null,
    );

    final error = await saveWakeWord(param: model);

    if (error != null) {
      emit(WakeWordRecorderError(error.message));
    } else {
      emit(const WakeWordRecorderSaved());
    }
  }

  /// Reset to initial state
  void reset() {
    _recognizedText = null;
    _audioPath = null;
    emit(const WakeWordRecorderModelReady(isReady: true));
  }
}
