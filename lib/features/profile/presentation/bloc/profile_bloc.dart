import 'package:app/features/profile/domain/entities/profile_entity.dart';
import 'package:app/features/security/domain/usecases/pin_usecases.dart';
import 'package:app/features/security/domain/usecases/security_questions_usecases.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/service_locator.dart';
import '../../../../shared/widgets/pick_image.dart';
import '../../../sync/domain/usecases/sync_usecases.dart';
import '../../data/models/profile_model.dart';
import '../../domain/usecases/auth_usecases.dart';
import '../../domain/usecases/profile_local_usecases.dart';
import '../../domain/usecases/profile_remote_usecasses.dart';
import 'profile_event.dart';
import 'profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  ProfileBloc() : super(ProfileInitial()) {
    on<LoadProfileEvent>(_onLoadProfile);
    on<UpdateProfileEvent>(_onUpdateProfile);
    on<UpdateProfilePictureEvent>(_onUpdateProfilePicture); // NEW HANDLER
    on<SignUpEvent>(_onSignUp);
    on<LoginEvent>(_onLogin);
    on<LogoutEvent>(_onLogout);
    on<CheckAuthStateEvent>(_onCheckAuthState);
    on<SendEmailVerificationEvent>(_onSendEmailVerification);
    on<CheckEmailVerificationEvent>(_onCheckEmailVerification);
    on<SendPasswordResetEvent>(_onSendPasswordReset);
    on<DeleteAccountEvent>(_onDeleteAccount);
    on<CheckPasswordChangedEvent>(_onCheckPasswordChanged);
  }

  // ========== Load Profile from Local DB ==========
  Future<void> _onLoadProfile(
    LoadProfileEvent event,
    Emitter<ProfileState> emit,
  ) async {
    emit(ProfileLoading());

    final isLoggedIn = await sl<CheckAuthStateUseCase>().call(param: null);
    final isEmailVerified = await sl<CheckEmailVerificationUseCase>().call(
      param: null,
    );
    final result = await sl<MyGetUserUC>().call(param: null);

    result.fold(
      (error) => emit(ProfileEmpty(isLoggedIn: isLoggedIn)),
      (user) => emit(
        ProfileLoaded(
          user: user,
          isLoggedIn: isLoggedIn,
          isEmailVerified: isEmailVerified,
        ),
      ),
    );
  }

  // ========== Update Profile ==========
  Future<void> _onUpdateProfile(
    UpdateProfileEvent event,
    Emitter<ProfileState> emit,
  ) async {
    emit(ProfileLoading());

    final isLoggedIn = await sl<CheckAuthStateUseCase>().call(param: null);
    final isEmailVerified = await sl<CheckEmailVerificationUseCase>().call(
      param: null,
    );

    if (isLoggedIn) {
      // Update Firestore first
      final remoteError = await sl<UpdateUserRemoteUseCase>().call(
        param: event.user,
      );

      if (remoteError != null) {
        emit(ProfileError(remoteError.message));
        return;
      }
    }

    // Update local DB
    final localError = await sl<MySaveOrUpdateUserUC>().call(param: event.user);

    if (localError != null) {
      emit(ProfileError(localError.message));
      return;
    }

    // Reload profile
    final result = await sl<MyGetUserUC>().call(param: null);
    result.fold(
      (error) => emit(ProfileError(error.message)),
      (user) => emit(
        ProfileSuccess(
          message: 'Profile updated successfully',
          user: user,
          isLoggedIn: isLoggedIn,
          isEmailVerified: isEmailVerified,
        ),
      ),
    );
  }

  // ========== NEW: Update Profile Picture ==========
  Future<void> _onUpdateProfilePicture(
    UpdateProfilePictureEvent event,
    Emitter<ProfileState> emit,
  ) async {
    emit(ProfileLoading(message: 'Uploading profile picture...'));

    // Get current user
    final userResult = await sl<MyGetUserUC>().call(param: null);

    MyUserModel currentUser;
    currentUser = userResult.fold(
      (error) => MyUserModel(),
      (user) => MyUserModel.fromEntity(user),
    );

    // Process image: Pick → Compress → Upload → Get paths
    final result = await MyPickImage.instance.processImageAndReturnLocalPath(
      source: event.source,
    );

    if (result == null) {
      emit(ProfileError('Image selection cancelled or failed'));
      return;
    }

    // Update user model with new image paths
    final updatedUser = currentUser.copyWith(
      profilePicLocalPath: result,
      profilePicUrl: null,
    );

    MyUserEntity? entity = updatedUser.toEntitySafe().fold(
      (er) => null,
      (en) => en,
    );
    if (entity == null) {
      emit(ProfileError('Model to Entity Error'));
      return;
    }

    // Check if logged in
    final isLoggedIn = await sl<CheckAuthStateUseCase>().call(param: null);
    final isEmailVerified = await sl<CheckEmailVerificationUseCase>().call(
      param: null,
    );

    emit(
      ProfileSuccess(
        message: 'Profile picture updated successfully',
        user: entity,
        isLoggedIn: isLoggedIn,
        isEmailVerified: isEmailVerified,
      ),
    );
  }

  // ========== Sign Up ==========
  Future<void> _onSignUp(SignUpEvent event, Emitter<ProfileState> emit) async {
    emit(ProfileLoading());

    // Create auth account
    final authResult = await sl<SignUpUseCase>().call(
      param: SignUpParams(email: event.email, password: event.password),
    );

    String? uid;
    authResult.fold((error) {
      emit(ProfileError(error.message));
      return;
    }, (userId) => uid = userId);

    if (uid == null) return;

    // Create user model
    final userModel = MyUserModel(
      id: uid,
      name: event.name,
      email: event.email,
      phoneNumber: event.phone,
      downloaded: true,
    );

    // Save to Firestore
    final remoteError = await sl<SaveUserRemoteUseCase>().call(
      param: userModel,
    );

    if (remoteError != null) {
      emit(ProfileError(remoteError.message));
      return;
    }

    // Replace user-id placeholders if user has local data
    await sl<ReplaceUserIdPlaceholdersUseCase>().call(param: uid!);

    // Save to local DB
    final localError = await sl<MySaveOrUpdateUserUC>().call(param: userModel);

    if (localError != null) {
      emit(ProfileError(localError.message));
      return;
    }

    // Send email verification AFTER saving user
    emit(ProfileLoading(message: 'Sending verification email...'));
    final verificationError = await sl<SendEmailVerificationUseCase>().call(
      param: null,
    );

    // Reload profile
    final result = await sl<MyGetUserUC>().call(param: null);
    result.fold((error) => emit(ProfileError(error.message)), (user) {
      if (verificationError != null) {
        // Account created but verification email failed
        emit(
          ProfileSuccess(
            message:
                'Account created! However, verification email failed to send. Please use resend option.',
            user: user,
            isLoggedIn: true,
            isEmailVerified: false,
          ),
        );
      } else {
        // Account created and verification email sent
        emit(
          ProfileSuccess(
            message:
                'Account created successfully! Please check your email for verification link.',
            user: user,
            isLoggedIn: true,
            isEmailVerified: false,
          ),
        );
      }
    });
  }

  // ========== Login ==========
  Future<void> _onLogin(LoginEvent event, Emitter<ProfileState> emit) async {
    emit(ProfileLoading());

    // Login
    final authResult = await sl<LoginUseCase>().call(
      param: LoginParams(email: event.email, password: event.password),
    );

    String? uid;
    authResult.fold((error) {
      emit(ProfileError(error.message));
      return;
    }, (userId) => uid = userId);

    if (uid == null) return;

    // Check email verification
    final isEmailVerified = await sl<CheckEmailVerificationUseCase>().call(
      param: null,
    );

    // If not verified, send verification email
    if (!isEmailVerified) {
      emit(ProfileLoading(message: 'Sending verification email...'));
      await sl<SendEmailVerificationUseCase>().call(param: null);
    }

    // Get user from Firestore
    final remoteResult = await sl<GetUserRemoteUseCase>().call(param: uid!);

    MyUserModel? userModel;
    remoteResult.fold((error) {
      emit(ProfileError(error.message));
      return;
    }, (user) => userModel = MyUserModel.fromEntity(user));

    if (userModel == null) return;

    // Check if user has Firestore data
    emit(ProfileLoading(message: 'Checking for cloud data...'));

    final hasFirestoreData = await sl<CheckUserHasFirestoreDataUseCase>().call(
      param: uid!,
    );

    if (hasFirestoreData) {
      userModel = userModel!.copyWith(downloaded: false);
    } else {
      userModel = userModel!.copyWith(downloaded: true);
    }

    // Replace user-id placeholders if user has local data
    await sl<ReplaceUserIdPlaceholdersUseCase>().call(param: uid!);

    // Save to local DB
    final localError = await sl<MySaveOrUpdateUserUC>().call(param: userModel!);

    if (localError != null) {
      emit(ProfileError(localError.message));
      return;
    }

    // Reload profile
    final result = await sl<MyGetUserUC>().call(param: null);
    result.fold(
      (error) => emit(ProfileError(error.message)),
      (user) => emit(
        ProfileSuccess(
          message: isEmailVerified
              ? 'Logged in successfully'
              : 'Logged in successfully! Please verify your email to access all features.',
          user: user,
          isLoggedIn: true,
          isEmailVerified: isEmailVerified,
        ),
      ),
    );
  }

  // ========== Logout ==========
  Future<void> _onLogout(LogoutEvent event, Emitter<ProfileState> emit) async {
    emit(ProfileLoading());

    // Clear all local data
    final clearError = await sl<ClearAllLocalDataUseCase>().call(param: null);

    if (clearError != null) {
      emit(ProfileError(clearError.message));
      return;
    }

    // Sign out from Firebase
    final error = await sl<LogoutUseCase>().call(param: null);

    if (error != null) {
      emit(ProfileError(error.message));
      return;
    }

    // Emit empty state (no local data)
    emit(ProfileEmpty(isLoggedIn: false));
  }

  // ========== Check Auth State ==========
  Future<void> _onCheckAuthState(
    CheckAuthStateEvent event,
    Emitter<ProfileState> emit,
  ) async {
    final isLoggedIn = await sl<CheckAuthStateUseCase>().call(param: null);
    final isEmailVerified = await sl<CheckEmailVerificationUseCase>().call(
      param: null,
    );
    final result = await sl<MyGetUserUC>().call(param: null);

    result.fold(
      (error) => emit(ProfileEmpty(isLoggedIn: isLoggedIn)),
      (user) => emit(
        ProfileLoaded(
          user: user,
          isLoggedIn: isLoggedIn,
          isEmailVerified: isEmailVerified,
        ),
      ),
    );
  }

  // ========== Send Email Verification ==========
  Future<void> _onSendEmailVerification(
    SendEmailVerificationEvent event,
    Emitter<ProfileState> emit,
  ) async {
    emit(ProfileLoading(message: 'Sending verification email...'));

    final error = await sl<SendEmailVerificationUseCase>().call(param: null);

    if (error != null) {
      emit(ProfileError(error.message));
      return;
    }

    // Get user email for success message
    final result = await sl<MyGetUserUC>().call(param: null);
    result.fold(
      (error) => emit(ProfileError(error.message)),
      (user) => emit(EmailVerificationSent(user.email)),
    );
  }

  // ========== Check Email Verification ==========
  Future<void> _onCheckEmailVerification(
    CheckEmailVerificationEvent event,
    Emitter<ProfileState> emit,
  ) async {
    emit(ProfileLoading(message: 'Checking verification status...'));

    final isVerified = await sl<CheckEmailVerificationUseCase>().call(
      param: null,
    );

    if (isVerified) {
      emit(
        EmailVerificationChecked(
          isVerified: true,
          message: 'Email verified successfully!',
        ),
      );
    } else {
      emit(
        EmailVerificationChecked(
          isVerified: false,
          message:
              'Email not verified yet. Please check your inbox and click the verification link.',
        ),
      );
    }
  }

  // ========== Send Password Reset Email ==========
  Future<void> _onSendPasswordReset(
    SendPasswordResetEvent event,
    Emitter<ProfileState> emit,
  ) async {
    emit(ProfileLoading(message: 'Sending reset link...'));

    final error = await sl<SendPasswordResetUseCase>().call(param: event.email);

    if (error != null) {
      emit(ProfileError(error.message));
      return;
    }

    emit(PasswordResetSent(event.email));
  }

  // ========== Delete Account ==========
  Future<void> _onDeleteAccount(
    DeleteAccountEvent event,
    Emitter<ProfileState> emit,
  ) async {
    emit(AccountDeleting());

    try {
      // Step 1: Get user email
      final email = await sl<GetCurrentUserEmailUseCase>().call(param: null);
      if (email == null) {
        emit(ProfileError('Unable to get user email'));
        return;
      }

      // Step 2: Re-authenticate
      final reAuthError = await sl<ReAuthenticateUseCase>().call(
        param: ReAuthenticateParams(email: email, password: event.password),
      );

      if (reAuthError != null) {
        emit(ProfileError(reAuthError.message));
        return;
      }

      // Step 3: Get user ID for Firestore deletion
      final userId = await sl<GetCurrentUserIdUseCase>().call(param: null);

      // Step 4: Delete Firestore user document
      if (userId != null) {
        try {
          await FirebaseFirestore.instance
              .collection('users')
              .doc(userId)
              .delete();
        } catch (e) {
          // Continue even if Firestore deletion fails
        }
      }

      // Step 5: Clear all local data (PINs, security questions, notes, etc.)
      final clearError = await sl<ClearAllLocalDataUseCase>().call(param: null);
      if (clearError != null) {
        emit(ProfileError(clearError.message));
        return;
      }

      // Step 6: Delete Firebase Auth account
      final deleteError = await sl<DeleteAccountUseCase>().call(param: null);
      if (deleteError != null) {
        emit(ProfileError(deleteError.message));
        return;
      }

      // Delete PINs
      final originalError = await sl<DeleteOriginalPinUseCase>().call(
        param: null,
      );
      if (originalError != null) {
        emit(ProfileError(originalError.message));
        return;
      }

      final stealthError = await sl<DeleteStealthPinUseCase>().call(
        param: null,
      );
      if (stealthError != null) {
        emit(ProfileError(stealthError.message));
        return;
      }

      // Delete security questions
      final questionsError = await sl<DeleteSecurityQuestionsUseCase>().call(
        param: null,
      );
      if (questionsError != null) {
        emit(ProfileError(questionsError.message));
        return;
      }

      // Step 7: Success
      emit(
        AccountDeleted(
          message: 'Account deleted successfully. All data has been removed.',
        ),
      );
    } catch (e) {
      emit(ProfileError('Failed to delete account: ${e.toString()}'));
    }
  }

  // ========== Check if Password Changed (Background Check) ==========
  Future<void> _onCheckPasswordChanged(
    CheckPasswordChangedEvent event,
    Emitter<ProfileState> emit,
  ) async {
    final passwordChanged = await sl<CheckIfPasswordChangedUseCase>().call(
      param: event.lastKnownPassword,
    );

    if (passwordChanged) {
      // Password was changed, auto logout
      emit(ProfileLoading(message: 'Password changed, logging out...'));

      // Clear all local data
      await sl<ClearAllLocalDataUseCase>().call(param: null);

      // Sign out from Firebase
      await sl<LogoutUseCase>().call(param: null);

      // Emit password changed state
      emit(PasswordChangedDetected());
    }
  }
}
