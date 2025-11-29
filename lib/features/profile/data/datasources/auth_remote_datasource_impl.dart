import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/errors/error.dart';
import 'auth_remote_datasource.dart';

class AuthRemoteDatasourceImpl implements AuthRemoteDatasource {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  @override
  Future<Either<MyError, String>> signUp({
    required String email,
    required String password,
  }) async {
    try {
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final uid = userCredential.user?.uid;
      if (uid == null) {
        return Left(MyError('Account creation failed. Please try again'));
      }

      return Right(uid);
    } on FirebaseAuthException catch (e) {
      return Left(MyError(_mapAuthError(e)));
    } catch (e) {
      return Left(
        MyError('Unable to create account. Please check your connection'),
      );
    }
  }

  @override
  Future<Either<MyError, String>> login({
    required String email,
    required String password,
  }) async {
    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final uid = userCredential.user?.uid;
      if (uid == null) {
        return Left(MyError('Login failed. Please try again'));
      }

      return Right(uid);
    } on FirebaseAuthException catch (e) {
      return Left(MyError(_mapAuthError(e)));
    } catch (e) {
      return Left(MyError('Unable to sign in. Please check your connection'));
    }
  }

  @override
  Future<MyError?> logout() async {
    try {
      await _auth.signOut();
      return null;
    } catch (e) {
      return MyError('Unable to sign out. Please try again');
    }
  }

  @override
  String? getCurrentUserId() {
    return _auth.currentUser?.uid;
  }

  @override
  bool isLoggedIn() {
    return _auth.currentUser != null;
  }

  // ========== Email Verification Methods ==========
  @override
  Future<MyError?> sendEmailVerification() async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        return MyError('No user is currently logged in');
      }

      if (user.emailVerified) {
        return MyError('Email is already verified');
      }

      await user.sendEmailVerification();
      return null;
    } on FirebaseAuthException catch (e) {
      return MyError(_mapAuthError(e));
    } catch (e) {
      return MyError('Unable to send verification email. Please try again');
    }
  }

  @override
  Future<bool> isEmailVerified() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return false;

      // Reload user to get latest verification status
      await user.reload();
      final refreshedUser = _auth.currentUser;
      return refreshedUser?.emailVerified ?? false;
    } catch (e) {
      return false;
    }
  }

  // ========== Password Reset Method ==========
  @override
  Future<MyError?> sendPasswordResetEmail({required String email}) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
      return null;
    } on FirebaseAuthException catch (e) {
      return MyError(_mapAuthError(e));
    } catch (e) {
      return MyError('Unable to send reset email. Please try again');
    }
  }

  // ========== NEW: Get Current User Email ==========
  @override
  String? getCurrentUserEmail() {
    return _auth.currentUser?.email;
  }

  // ========== NEW: Re-authenticate User ==========
  @override
  Future<MyError?> reAuthenticate({
    required String email,
    required String password,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        return MyError('No user is currently logged in');
      }

      final credential = EmailAuthProvider.credential(
        email: email,
        password: password,
      );

      await user.reauthenticateWithCredential(credential);
      return null;
    } on FirebaseAuthException catch (e) {
      return MyError(_mapAuthError(e));
    } catch (e) {
      return MyError('Unable to verify credentials. Please try again');
    }
  }

  // ========== NEW: Delete Account ==========
  @override
  Future<MyError?> deleteAccount() async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        return MyError('No user is currently logged in');
      }

      await user.delete();
      return null;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'requires-recent-login') {
        return MyError(
          'For security, please verify your password before deleting your account',
        );
      }
      return MyError(_mapAuthError(e));
    } catch (e) {
      return MyError('Unable to delete account. Please try again');
    }
  }

  // ========== NEW: Check if Password Changed ==========
  @override
  Future<bool> checkIfPasswordChanged(String lastKnownPassword) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return true;

      final email = user.email;
      if (email == null) return true;

      // Try to re-authenticate with last known password
      final credential = EmailAuthProvider.credential(
        email: email,
        password: lastKnownPassword,
      );

      await user.reauthenticateWithCredential(credential);
      return false; // Re-auth successful = password NOT changed
    } on FirebaseAuthException catch (e) {
      if (e.code == 'wrong-password' || e.code == 'invalid-credential') {
        return true; // Re-auth failed = password WAS changed
      }
      return false; // Other errors, assume password not changed
    } catch (e) {
      return false; // Network error, assume password not changed
    }
  }

  String _mapAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'weak-password':
        return 'Password is too weak. Please use a stronger password';
      case 'email-already-in-use':
        return 'This email is already registered. Please sign in instead';
      case 'user-not-found':
        return 'No account found with this email. Please sign up first';
      case 'wrong-password':
        return 'Incorrect password. Please try again';
      case 'invalid-email':
        return 'Please enter a valid email address';
      case 'user-disabled':
        return 'This account has been disabled. Contact support for help';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later';
      case 'operation-not-allowed':
        return 'Email/password sign-in is not enabled. Contact support';
      case 'invalid-credential':
        return 'Invalid email or password. Please check and try again';
      case 'network-request-failed':
        return 'Connection error. Please check your internet and try again';
      case 'requires-recent-login':
        return 'For security, please sign in again to continue';
      default:
        return e.message ?? 'Authentication failed. Please try again';
    }
  }
}
