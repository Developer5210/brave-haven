import 'package:image_picker/image_picker.dart';

import '../../data/models/profile_model.dart';

abstract class ProfileEvent {}

// ========== Load Profile from Local DB ==========
class LoadProfileEvent extends ProfileEvent {}

// ========== Update Profile (handles both logged in/out cases) ==========
class UpdateProfileEvent extends ProfileEvent {
  final MyUserModel user;

  UpdateProfileEvent(this.user);
}

// ========== NEW: Update Profile Picture ==========
class UpdateProfilePictureEvent extends ProfileEvent {
  final ImageSource source; // Gallery or Camera

  UpdateProfilePictureEvent({required this.source});
}

// ========== Sign Up ==========
class SignUpEvent extends ProfileEvent {
  final String name;
  final String email;
  final String? phone;
  final String password;

  SignUpEvent({
    required this.name,
    required this.email,
    this.phone,
    required this.password,
  });
}

// ========== Login ==========
class LoginEvent extends ProfileEvent {
  final String email;
  final String password;

  LoginEvent({required this.email, required this.password});
}

// ========== Logout ==========
class LogoutEvent extends ProfileEvent {}

// ========== Check Auth State ==========
class CheckAuthStateEvent extends ProfileEvent {}

// ========== Send Email Verification ==========
class SendEmailVerificationEvent extends ProfileEvent {}

// ========== Check Email Verification ==========
class CheckEmailVerificationEvent extends ProfileEvent {}

// ========== Send Password Reset Email ==========
class SendPasswordResetEvent extends ProfileEvent {
  final String email;

  SendPasswordResetEvent(this.email);
}

// ========== Delete Account ==========
class DeleteAccountEvent extends ProfileEvent {
  final String password; // For re-authentication

  DeleteAccountEvent({required this.password});
}

// ========== Check Password Changed (Background) ==========
class CheckPasswordChangedEvent extends ProfileEvent {
  final String lastKnownPassword;

  CheckPasswordChangedEvent(this.lastKnownPassword);
}
