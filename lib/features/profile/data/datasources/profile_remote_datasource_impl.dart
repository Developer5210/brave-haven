import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';

import '../../../../core/errors/error.dart';
import '../models/profile_model.dart';
import 'profile_remote_datasource.dart';

class UserRemoteDatasourceImpl implements UserRemoteDatasource {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'users';

  @override
  Future<MyError?> saveUser(MyUserModel user) async {
    try {
      if (user.id == null || user.id!.isEmpty) {
        return MyError('Unable to save profile. User ID is missing');
      }

      await _firestore
          .collection(_collection)
          .doc(user.id)
          .set(user.toFirestore());

      return null;
    } on FirebaseException catch (e) {
      return MyError(_mapFirestoreError(e));
    } catch (e) {
      return MyError('Unable to save profile. Please check your connection');
    }
  }

  @override
  Future<Either<MyError, MyUserModel>> getUser(String userId) async {
    try {
      if (userId.isEmpty) {
        return Left(MyError('User ID is required'));
      }

      final doc = await _firestore.collection(_collection).doc(userId).get();

      if (!doc.exists) {
        return Left(MyError('Profile not found. Please sign up first'));
      }

      final data = doc.data();
      if (data == null) {
        return Left(MyError('Profile data is empty'));
      }

      return Right(MyUserModel.fromFirestore(userId, data));
    } on FirebaseException catch (e) {
      return Left(MyError(_mapFirestoreError(e)));
    } catch (e) {
      return Left(
        MyError('Unable to load profile. Please check your connection'),
      );
    }
  }

  @override
  Future<MyError?> updateUser(MyUserModel user) async {
    try {
      if (user.id == null || user.id!.isEmpty) {
        return MyError('Unable to update profile. User ID is missing');
      }

      await _firestore
          .collection(_collection)
          .doc(user.id)
          .update(user.toFirestore());

      return null;
    } on FirebaseException catch (e) {
      return MyError(_mapFirestoreError(e));
    } catch (e) {
      return MyError('Unable to update profile. Please check your connection');
    }
  }

  String _mapFirestoreError(FirebaseException e) {
    switch (e.code) {
      case 'permission-denied':
        return 'Access denied. Please sign in again';
      case 'unavailable':
        return 'Service unavailable. Please check your connection';
      case 'not-found':
        return 'Profile not found';
      case 'already-exists':
        return 'Profile already exists';
      case 'cancelled':
        return 'Operation cancelled. Please try again';
      case 'deadline-exceeded':
        return 'Request timed out. Please try again';
      case 'unauthenticated':
        return 'Please sign in to continue';
      default:
        return e.message ?? 'An error occurred. Please try again';
    }
  }
}
