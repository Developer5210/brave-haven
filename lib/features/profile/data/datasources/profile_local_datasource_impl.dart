import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:sqflite/sqflite.dart';

import '../../../../core/database_helper.dart';
import '../../../../core/errors/error.dart';
import '../models/profile_model.dart';
import 'profile_local_datasource.dart';

class UserLocalDatasourceImpl implements UserLocalDatasource {
  Database? _db;

  Future<Database> _dbOrOpen() async =>
      _db ??= await DatabaseHelper.instance.database;

  @override
  Future<MyError?> saveOrUpdate(MyUserModel user) async {
    try {
      final db = await _dbOrOpen();

      final err = user.validate();
      if (err != null) return err;

      // Delete all existing users first (ensure single row)
      await db.delete(_table);

      // Insert new user
      await db.insert(_table, user.toJson());
      return null;
    } on DatabaseException catch (e) {
      return _mapDbError(e, where: 'saveOrUpdate');
    } catch (e) {
      return MyError('Unable to save profile locally. Please try again');
    }
  }

  @override
  Future<Either<MyError, MyUserModel>> get() async {
    try {
      final db = await _dbOrOpen();
      final rows = await db.query(_table, limit: 1);
      if (rows.isEmpty) return Left(MyError('No profile found'));
      return Right(MyUserModel.fromJson(rows.first));
    } on DatabaseException catch (e) {
      return Left(_mapDbError(e, where: 'get'));
    } catch (e) {
      return Left(MyError('Unable to load profile. Please try again'));
    }
  }

  final _table = 'users';

  MyError _mapDbError(DatabaseException e, {String where = ''}) {
    if (e.isOpenFailedError()) {
      return MyError('Database initialization failed. Please restart the app');
    }
    if (e.isDatabaseClosedError()) {
      return MyError('Database connection lost. Please restart the app');
    }
    if (e.isNoSuchTableError(_table)) {
      return MyError('Profile storage not found. Please reinstall the app');
    }
    if (e.isSyntaxError()) {
      return MyError('Database error occurred. Please contact support');
    }
    if (e.isReadOnlyError()) {
      return MyError('Cannot save changes. Storage is read-only');
    }
    if (e.isUniqueConstraintError()) {
      return MyError('Duplicate entry detected. Please try again');
    }

    // Generic fallback
    return MyError('A storage error occurred. Please try again');
  }
}
