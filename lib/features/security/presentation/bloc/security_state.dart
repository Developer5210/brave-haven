// lib/features/security/presentation/bloc/security_state.dart

/// Base state for all security-related states
abstract class SecurityState {}

/// Initial state
class SecurityInitial extends SecurityState {}

/// PIN existence states
class PinsExist extends SecurityState {}

class PinsNotExist extends SecurityState {}

/// PIN verification states
class PinVerifying extends SecurityState {}

class PinVerifiedOriginal extends SecurityState {}

class PinVerifiedStealth extends SecurityState {}

class PinVerificationFailed extends SecurityState {
  final String message;

  PinVerificationFailed(this.message);
}

/// PIN save state
class PinSaved extends SecurityState {}

/// Security Questions states
class SecurityQuestionsRequired extends SecurityState {}

class SecurityQuestionsSaved extends SecurityState {}

class SecurityQuestionsVerifying extends SecurityState {}

class SecurityQuestionsVerified extends SecurityState {}

class SecurityQuestionsVerificationFailed extends SecurityState {
  final String message;

  SecurityQuestionsVerificationFailed(this.message);
}

class SecurityQuestionsNotExist extends SecurityState {}

/// Navigation states
class NavigateToRecovery extends SecurityState {}

/// Error and success states
class SecurityError extends SecurityState {
  final String message;

  SecurityError(this.message);
}

class PinsSetupComplete extends SecurityState {}

class AllDataCleared extends SecurityState {}
