// lib/features/interest_profile/data/datasources/interest_profile_local_datasource_impl.dart
import 'package:dartz/dartz.dart';
import 'package:sqflite/sqflite.dart';

import '../../../../core/database_helper.dart';
import '../../../../core/errors/error.dart';
import '../models/interest_profile_model.dart';
import 'interest_profile_local_datasource.dart';

class InterestProfileLocalDatasourceImpl
    implements InterestProfileLocalDatasource {
  final DatabaseHelper _databaseHelper;

  static const String _tableName = 'interest_profiles';

  InterestProfileLocalDatasourceImpl(this._databaseHelper);

  Database? _db;

  Future<Database> _getDatabase() async {
    _db ??= await _databaseHelper.database;
    return _db!;
  }

  @override
  Future<Either<MyError, void>> save(InterestProfileModel profile) async {
    try {
      final db = await _getDatabase();

      final validationError = profile.validate();
      if (validationError != null) return Left(validationError);

      // Check if profile already exists
      final existing = await db.query(
        _tableName,
        where: 'profile_id = ?',
        whereArgs: [profile.profileId],
        limit: 1,
      );

      if (existing.isNotEmpty) {
        return Left(MyError('Profile already exists'));
      }

      final data = profile
          .copyWith(
            lastModifiedAt: DateTime.now(),
            isSynced: false,
            syncError: null,
          )
          .toJson();

      await db.insert(
        _tableName,
        data,
        conflictAlgorithm: ConflictAlgorithm.abort,
      );

      return const Right(null);
    } on DatabaseException catch (e) {
      return Left(_mapDatabaseError(e, 'save'));
    } catch (e) {
      return Left(MyError('Failed to save profile: $e'));
    }
  }

  @override
  Future<Either<MyError, void>> update(InterestProfileModel profile) async {
    try {
      final db = await _getDatabase();

      final validationError = profile.validate();
      if (validationError != null) return Left(validationError);

      // Ensure profile exists
      final existing = await db.query(
        _tableName,
        where: 'profile_id = ?',
        whereArgs: [profile.profileId],
        limit: 1,
      );

      if (existing.isEmpty) {
        return Left(MyError('Profile not found'));
      }

      final data = profile
          .copyWith(
            lastModifiedAt: DateTime.now(),
            isSynced: false,
            syncError: null,
          )
          .toJson();

      final count = await db.update(
        _tableName,
        data,
        where: 'profile_id = ?',
        whereArgs: [profile.profileId],
        conflictAlgorithm: ConflictAlgorithm.abort,
      );

      if (count == 0) {
        return Left(MyError('Update affected 0 rows'));
      }

      return const Right(null);
    } on DatabaseException catch (e) {
      return Left(_mapDatabaseError(e, 'update'));
    } catch (e) {
      return Left(MyError('Failed to update profile: $e'));
    }
  }

  @override
  Future<Either<MyError, void>> delete(String profileId) async {
    try {
      final db = await _getDatabase();

      final count = await db.delete(
        _tableName,
        where: 'profile_id = ?',
        whereArgs: [profileId],
      );

      if (count == 0) {
        return Left(MyError('Profile not found'));
      }

      return const Right(null);
    } on DatabaseException catch (e) {
      return Left(_mapDatabaseError(e, 'delete'));
    } catch (e) {
      return Left(MyError('Failed to delete profile: $e'));
    }
  }

  @override
  Future<Either<MyError, List<InterestProfileModel>>> getAll() async {
    try {
      final db = await _getDatabase();

      final rows = await db.query(_tableName, orderBy: 'last_modified_at DESC');

      final profiles = rows
          .map((json) => InterestProfileModel.fromJson(json))
          .toList();

      return Right(profiles);
    } on DatabaseException catch (e) {
      return Left(_mapDatabaseError(e, 'getAll'));
    } catch (e) {
      return Left(MyError('Failed to get all profiles: $e'));
    }
  }

  // ========== Error Handling ==========

  MyError _mapDatabaseError(DatabaseException e, String operation) {
    final context = operation.isNotEmpty ? ' ($operation)' : '';

    if (e.isOpenFailedError()) {
      return MyError('Database open failed$context');
    }
    if (e.isDatabaseClosedError()) {
      return MyError('Database is closed$context');
    }
    if (e.isNoSuchTableError(_tableName)) {
      return MyError('Table "$_tableName" not found$context');
    }
    if (e.isUniqueConstraintError()) {
      return MyError('Unique constraint violation$context');
    }
    if (e.isSyntaxError()) {
      return MyError('SQL syntax error$context');
    }

    return MyError('Database error$context: ${e.toString()}');
  }
}
