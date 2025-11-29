import 'package:dartz/dartz.dart';

import '../../../../core/errors/error.dart';
import '../../../../core/service_locator.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final _authSource = sl<AuthRemoteDatasource>();

  @override
  Future<Either<MyError, String>> signUp({
    required String email,
    required String password,
  }) {
    return _authSource.signUp(email: email, password: password);
  }

  @override
  Future<Either<MyError, String>> login({
    required String email,
    required String password,
  }) {
    return _authSource.login(email: email, password: password);
  }

  @override
  Future<MyError?> logout() {
    return _authSource.logout();
  }

  @override
  String? getCurrentUserId() {
    return _authSource.getCurrentUserId();
  }

  @override
  bool isLoggedIn() {
    return _authSource.isLoggedIn();
  }

  // ========== Email Verification Methods ==========
  @override
  Future<MyError?> sendEmailVerification() {
    return _authSource.sendEmailVerification();
  }

  @override
  Future<bool> isEmailVerified() {
    return _authSource.isEmailVerified();
  }

  // ========== Password Reset Method ==========
  @override
  Future<MyError?> sendPasswordResetEmail({required String email}) {
    return _authSource.sendPasswordResetEmail(email: email);
  }

  // ========== NEW: Get Current User Email ==========
  @override
  String? getCurrentUserEmail() {
    return _authSource.getCurrentUserEmail();
  }

  // ========== NEW: Re-authenticate User ==========
  @override
  Future<MyError?> reAuthenticate({
    required String email,
    required String password,
  }) {
    return _authSource.reAuthenticate(email: email, password: password);
  }

  // ========== NEW: Delete Account ==========
  @override
  Future<MyError?> deleteAccount() {
    return _authSource.deleteAccount();
  }

  // ========== NEW: Check if Password Changed ==========
  @override
  Future<bool> checkIfPasswordChanged(String lastKnownPassword) {
    return _authSource.checkIfPasswordChanged(lastKnownPassword);
  }
}
