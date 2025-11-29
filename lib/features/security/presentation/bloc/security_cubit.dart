// lib/features/security/presentation/bloc/security_cubit.dart
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../profile/domain/usecases/auth_usecases.dart';
import '../../../sync/domain/usecases/sync_usecases.dart';
import '../../domain/usecases/pin_usecases.dart';
import '../../domain/usecases/security_questions_usecases.dart';
import 'security_state.dart';

class SecurityCubit extends Cubit<SecurityState> {
  final ArePinsExistUseCase _arePinsExistUseCase;
  final AreSecurityQuestionsExistUseCase _areSecurityQuestionsExistUseCase;
  final SaveOriginalPinUseCase _saveOriginalPinUseCase;
  final SaveStealthPinUseCase _saveStealthPinUseCase;
  final GetOriginalPinUseCase _getOriginalPinUseCase;
  final GetStealthPinUseCase _getStealthPinUseCase;
  final SaveSecurityQuestionsUseCase _saveSecurityQuestionsUseCase;
  final GetSecurityQuestionsUseCase _getSecurityQuestionsUseCase;
  final DeleteOriginalPinUseCase _deleteOriginalPinUseCase;
  final DeleteStealthPinUseCase _deleteStealthPinUseCase;
  final DeleteSecurityQuestionsUseCase _deleteSecurityQuestionsUseCase;
  final LogoutUseCase _logoutUseCase;
  final ClearAllLocalDataUseCase _clearAllLocalDataUseCase;

  SecurityCubit({
    required ArePinsExistUseCase arePinsExistUseCase,
    required AreSecurityQuestionsExistUseCase areSecurityQuestionsExistUseCase,
    required SaveOriginalPinUseCase saveOriginalPinUseCase,
    required SaveStealthPinUseCase saveStealthPinUseCase,
    required GetOriginalPinUseCase getOriginalPinUseCase,
    required GetStealthPinUseCase getStealthPinUseCase,
    required SaveSecurityQuestionsUseCase saveSecurityQuestionsUseCase,
    required GetSecurityQuestionsUseCase getSecurityQuestionsUseCase,
    required DeleteOriginalPinUseCase deleteOriginalPinUseCase,
    required DeleteStealthPinUseCase deleteStealthPinUseCase,
    required DeleteSecurityQuestionsUseCase deleteSecurityQuestionsUseCase,
    required LogoutUseCase logoutUseCase,
    required ClearAllLocalDataUseCase clearAllLocalDataUseCase,
  }) : _arePinsExistUseCase = arePinsExistUseCase,
       _areSecurityQuestionsExistUseCase = areSecurityQuestionsExistUseCase,
       _saveOriginalPinUseCase = saveOriginalPinUseCase,
       _saveStealthPinUseCase = saveStealthPinUseCase,
       _getOriginalPinUseCase = getOriginalPinUseCase,
       _getStealthPinUseCase = getStealthPinUseCase,
       _saveSecurityQuestionsUseCase = saveSecurityQuestionsUseCase,
       _getSecurityQuestionsUseCase = getSecurityQuestionsUseCase,
       _deleteOriginalPinUseCase = deleteOriginalPinUseCase,
       _deleteStealthPinUseCase = deleteStealthPinUseCase,
       _deleteSecurityQuestionsUseCase = deleteSecurityQuestionsUseCase,
       _logoutUseCase = logoutUseCase,
       _clearAllLocalDataUseCase = clearAllLocalDataUseCase,
       super(SecurityInitial());

  /// Check if PINs and security questions exist
  Future<void> checkPinsExist() async {
    final pinsExist = await _arePinsExistUseCase.call(param: null);
    final questionsExist = await _areSecurityQuestionsExistUseCase.call(
      param: null,
    );

    if (!pinsExist || !questionsExist) {
      emit(PinsNotExist());
    } else {
      emit(PinsExist());
    }
  }

  /// Save original PIN
  Future<void> saveOriginalPin(String pin) async {
    final error = await _saveOriginalPinUseCase.call(param: pin);

    if (error != null) {
      emit(SecurityError(error.message));
    } else {
      emit(PinSaved());
    }
  }

  /// Save stealth PIN with validation
  Future<void> saveStealthPin(String pin) async {
    final originalPin = await _getOriginalPinUseCase.call(param: null);

    if (pin == originalPin) {
      emit(SecurityError("Pins can't be same, please enter different pins"));
      return;
    }

    final error = await _saveStealthPinUseCase.call(param: pin);

    if (error != null) {
      emit(SecurityError(error.message));
    } else {
      emit(PinSaved());
    }
  }

  /// Save security questions
  Future<void> saveSecurityQuestions(
    List<Map<String, String>> questionsAndAnswers,
  ) async {
    final error = await _saveSecurityQuestionsUseCase.call(
      param: questionsAndAnswers,
    );

    if (error != null) {
      emit(SecurityError(error.message));
    } else {
      emit(SecurityQuestionsSaved());
    }
  }

  /// Verify entered PIN
  Future<void> verifyPin(String enteredPin) async {
    emit(PinVerifying());

    final originalPin = await _getOriginalPinUseCase.call(param: null);
    final stealthPin = await _getStealthPinUseCase.call(param: null);

    if (enteredPin == originalPin) {
      emit(PinVerifiedOriginal());
    } else if (enteredPin == stealthPin) {
      emit(PinVerifiedStealth());
    } else {
      emit(PinVerificationFailed('Incorrect PIN'));
    }
  }

  /// Verify security answers
  Future<void> verifySecurityAnswers(List<String> userAnswers) async {
    emit(SecurityQuestionsVerifying());

    final savedQuestions = await _getSecurityQuestionsUseCase.call(param: null);

    if (savedQuestions == null || savedQuestions.length != 3) {
      emit(SecurityQuestionsVerificationFailed('Security questions not found'));
      return;
    }

    bool allCorrect = true;
    for (int i = 0; i < 3; i++) {
      final savedAnswer = savedQuestions[i]['answer']?.toLowerCase().trim();
      final userAnswer = userAnswers[i].toLowerCase().trim();

      if (savedAnswer != userAnswer) {
        allCorrect = false;
        break;
      }
    }

    if (allCorrect) {
      emit(SecurityQuestionsVerified());
    } else {
      emit(
        SecurityQuestionsVerificationFailed(
          'One or more answers are incorrect',
        ),
      );
    }
  }

  /// Check if security questions exist for recovery
  Future<void> checkSecurityQuestionsExist() async {
    final exist = await _areSecurityQuestionsExistUseCase.call(param: null);

    if (exist) {
      emit(NavigateToRecovery());
    } else {
      emit(SecurityQuestionsNotExist());
    }
  }

  /// Clear all security data (PINs, questions, and user data)
  Future<void> clearAllSecurityData() async {
    emit(PinVerifying());

    try {
      // Delete PINs
      final originalError = await _deleteOriginalPinUseCase.call(param: null);
      if (originalError != null) {
        emit(SecurityError(originalError.message));
        return;
      }

      final stealthError = await _deleteStealthPinUseCase.call(param: null);
      if (stealthError != null) {
        emit(SecurityError(stealthError.message));
        return;
      }

      // Delete security questions
      final questionsError = await _deleteSecurityQuestionsUseCase.call(
        param: null,
      );
      if (questionsError != null) {
        emit(SecurityError(questionsError.message));
        return;
      }

      // Clear remote data
      final remoteError = await _logoutUseCase.call(param: null);
      if (remoteError != null) {
        emit(SecurityError(remoteError.message));
        return;
      }

      // Clear local data
      final localError = await _clearAllLocalDataUseCase.call(param: null);
      if (localError != null) {
        emit(SecurityError(localError.message));
        return;
      }

      emit(AllDataCleared());
    } catch (e) {
      emit(SecurityError('Failed to clear data: ${e.toString()}'));
    }
  }
}
