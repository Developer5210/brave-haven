import '../../domain/entities/profile_entity.dart';

abstract class ProfileState {}

class ProfileInitial extends ProfileState {}

class ProfileLoading extends ProfileState {
  final String? message;

  ProfileLoading({this.message});
}

class ProfileLoaded extends ProfileState {
  final MyUserEntity user;
  final bool isLoggedIn;
  final bool isEmailVerified;

  ProfileLoaded({
    required this.user,
    required this.isLoggedIn,
    this.isEmailVerified = false,
  });
}

class ProfileEmpty extends ProfileState {
  final bool isLoggedIn;

  ProfileEmpty({required this.isLoggedIn});
}

class ProfileSuccess extends ProfileState {
  final String message;
  final MyUserEntity? user;
  final bool isLoggedIn;
  final bool isEmailVerified;

  ProfileSuccess({
    required this.message,
    this.user,
    required this.isLoggedIn,
    this.isEmailVerified = false,
  });
}

class ProfileError extends ProfileState {
  final String message;

  ProfileError(this.message);
}

class AuthStateChanged extends ProfileState {
  final MyUserEntity user;
  final bool isLoggedIn;
  final bool isEmailVerified;

  AuthStateChanged({
    required this.isLoggedIn,
    required this.user,
    this.isEmailVerified = false,
  });
}

// ========== Email Verification States ==========
class EmailVerificationSent extends ProfileState {
  final String email;

  EmailVerificationSent(this.email);
}

class EmailVerificationChecked extends ProfileState {
  final bool isVerified;
  final String message;

  EmailVerificationChecked({required this.isVerified, required this.message});
}

// ========== Password Reset States ==========
class PasswordResetSent extends ProfileState {
  final String email;

  PasswordResetSent(this.email);
}

// ========== NEW: Account Deletion States ==========
class AccountDeleting extends ProfileState {}

class AccountDeleted extends ProfileState {
  final String message;

  AccountDeleted({this.message = 'Account deleted successfully'});
}

// ========== NEW: Password Change Detection ==========
class PasswordChangedDetected extends ProfileState {
  final String message;

  PasswordChangedDetected({
    this.message =
        'Password changed. Please log in again with your new password.',
  });
}
