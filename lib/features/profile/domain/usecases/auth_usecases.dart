import 'package:dartz/dartz.dart';

import '../../../../core/errors/error.dart';
import '../../../../core/service_locator.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/auth_repository.dart';

// ========== Sign Up ==========
class SignUpParams {
  final String email;
  final String password;

  SignUpParams({required this.email, required this.password});
}

class SignUpUseCase
    implements MyUseCase<Either<MyError, String>, SignUpParams> {
  @override
  Future<Either<MyError, String>> call({required SignUpParams param}) {
    return sl<AuthRepository>().signUp(
      email: param.email,
      password: param.password,
    );
  }
}

// ========== Login ==========
class LoginParams {
  final String email;
  final String password;

  LoginParams({required this.email, required this.password});
}

class LoginUseCase implements MyUseCase<Either<MyError, String>, LoginParams> {
  @override
  Future<Either<MyError, String>> call({required LoginParams param}) {
    return sl<AuthRepository>().login(
      email: param.email,
      password: param.password,
    );
  }
}

// ========== Logout ==========
class LogoutUseCase implements MyUseCase<MyError?, dynamic> {
  @override
  Future<MyError?> call({required dynamic param}) {
    return sl<AuthRepository>().logout();
  }
}

// ========== Check Auth State ==========
class CheckAuthStateUseCase implements MyUseCase<bool, dynamic> {
  @override
  Future<bool> call({required dynamic param}) async {
    return sl<AuthRepository>().isLoggedIn();
  }
}

// ========== Get Current User ID ==========
class GetCurrentUserIdUseCase implements MyUseCase<String?, dynamic> {
  @override
  Future<String?> call({required dynamic param}) async {
    return sl<AuthRepository>().getCurrentUserId();
  }
}

// ========== Send Email Verification ==========
class SendEmailVerificationUseCase implements MyUseCase<MyError?, dynamic> {
  @override
  Future<MyError?> call({required dynamic param}) {
    return sl<AuthRepository>().sendEmailVerification();
  }
}

// ========== Check Email Verification ==========
class CheckEmailVerificationUseCase implements MyUseCase<bool, dynamic> {
  @override
  Future<bool> call({required dynamic param}) {
    return sl<AuthRepository>().isEmailVerified();
  }
}

// ========== Send Password Reset Email ==========
class SendPasswordResetUseCase implements MyUseCase<MyError?, String> {
  @override
  Future<MyError?> call({required String param}) {
    return sl<AuthRepository>().sendPasswordResetEmail(email: param);
  }
}

// ========== NEW: Get Current User Email ==========
class GetCurrentUserEmailUseCase implements MyUseCase<String?, dynamic> {
  @override
  Future<String?> call({required dynamic param}) async {
    return sl<AuthRepository>().getCurrentUserEmail();
  }
}

// ========== NEW: Re-authenticate User ==========
class ReAuthenticateParams {
  final String email;
  final String password;

  ReAuthenticateParams({required this.email, required this.password});
}

class ReAuthenticateUseCase
    implements MyUseCase<MyError?, ReAuthenticateParams> {
  @override
  Future<MyError?> call({required ReAuthenticateParams param}) {
    return sl<AuthRepository>().reAuthenticate(
      email: param.email,
      password: param.password,
    );
  }
}

// ========== NEW: Delete Account ==========
class DeleteAccountUseCase implements MyUseCase<MyError?, dynamic> {
  @override
  Future<MyError?> call({required dynamic param}) {
    return sl<AuthRepository>().deleteAccount();
  }
}

// ========== NEW: Check if Password Changed ==========
class CheckIfPasswordChangedUseCase implements MyUseCase<bool, String> {
  @override
  Future<bool> call({required String param}) {
    return sl<AuthRepository>().checkIfPasswordChanged(param);
  }
}
