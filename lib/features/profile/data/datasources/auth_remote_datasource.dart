import 'package:dartz/dartz.dart';

import '../../../../core/errors/error.dart';

abstract class AuthRemoteDatasource {
  Future<Either<MyError, String>> signUp({
    required String email,
    required String password,
  });

  Future<Either<MyError, String>> login({
    required String email,
    required String password,
  });

  Future<MyError?> logout();

  String? getCurrentUserId();

  bool isLoggedIn();

  // ========== Email Verification Methods ==========
  Future<MyError?> sendEmailVerification();

  Future<bool> isEmailVerified();

  // ========== Password Reset Method ==========
  Future<MyError?> sendPasswordResetEmail({required String email});

  // ========== NEW: Get Current User Email ==========
  String? getCurrentUserEmail();

  // ========== NEW: Re-authenticate User ==========
  Future<MyError?> reAuthenticate({
    required String email,
    required String password,
  });

  // ========== NEW: Delete Account ==========
  Future<MyError?> deleteAccount();

  // ========== NEW: Check if Password Changed ==========
  Future<bool> checkIfPasswordChanged(String lastKnownPassword);
}
