// lib/features/trusted_contacts/data/datasources/trusted_contact_local_datasource_impl.dart

import 'package:dartz/dartz.dart';
import 'package:sqflite/sqflite.dart';

import '../../../../core/database_helper.dart';
import '../../../../core/errors/error.dart';
import '../models/trusted_contact_model.dart';
import 'trusted_contact_local_datasource.dart';

class TrustedContactLocalDatasourceImpl
    implements TrustedContactLocalDatasource {
  static const _tableName = 'trusted_contacts';
  Database? _database;

  Future<Database> get _db async =>
      _database ??= await DatabaseHelper.instance.database;

  @override
  Future<Either<MyError, void>> save(TrustedContactModel contact) async {
    try {
      final db = await _db;

      // Validate before saving
      final validationError = contact.validate();
      if (validationError != null) return Left(validationError);

      // Check for duplicate
      final existing = await db.query(
        _tableName,
        where: 'contact_id = ?',
        whereArgs: [contact.contactId],
        limit: 1,
      );

      if (existing.isNotEmpty) {
        return Left(MyError('Contact already exists'));
      }

      // Prepare data with current timestamp
      final data = contact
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
      return Left(MyError('Failed to save contact: $e'));
    }
  }

  @override
  Future<Either<MyError, void>> update(TrustedContactModel contact) async {
    try {
      final db = await _db;

      // Validate before updating
      final validationError = contact.validate();
      if (validationError != null) return Left(validationError);

      // Check if contact exists
      final existing = await db.query(
        _tableName,
        where: 'contact_id = ?',
        whereArgs: [contact.contactId],
        limit: 1,
      );

      if (existing.isEmpty) {
        return Left(MyError('Contact not found'));
      }

      // Prepare data with updated timestamp
      final data = contact
          .copyWith(
            lastModifiedAt: DateTime.now(),
            isSynced: false,
            syncError: null,
          )
          .toJson();

      final rowsAffected = await db.update(
        _tableName,
        data,
        where: 'contact_id = ?',
        whereArgs: [contact.contactId],
        conflictAlgorithm: ConflictAlgorithm.abort,
      );

      if (rowsAffected == 0) {
        return Left(MyError('Failed to update contact'));
      }

      return const Right(null);
    } on DatabaseException catch (e) {
      return Left(_mapDatabaseError(e, 'update'));
    } catch (e) {
      return Left(MyError('Failed to update contact: $e'));
    }
  }

  @override
  Future<Either<MyError, void>> delete(String contactId) async {
    try {
      final db = await _db;
      final rowsDeleted = await db.delete(
        _tableName,
        where: 'contact_id = ?',
        whereArgs: [contactId],
      );

      if (rowsDeleted == 0) {
        return Left(MyError('Contact not found'));
      }

      return const Right(null);
    } on DatabaseException catch (e) {
      return Left(_mapDatabaseError(e, 'delete'));
    } catch (e) {
      return Left(MyError('Failed to delete contact: $e'));
    }
  }

  @override
  Future<Either<MyError, List<TrustedContactModel>>> getAll() async {
    try {
      final db = await _db;
      final results = await db.query(
        _tableName,
        orderBy: 'last_modified_at DESC',
      );

      final contacts = results
          .map((json) => TrustedContactModel.fromJson(json))
          .toList();

      return Right(contacts);
    } on DatabaseException catch (e) {
      return Left(_mapDatabaseError(e, 'getAll'));
    } catch (e) {
      return Left(MyError('Failed to get contacts: $e'));
    }
  }

  // ==================== Error Mapping ====================

  MyError _mapDatabaseError(DatabaseException e, String operation) {
    final context = operation.isEmpty ? '' : ' ($operation)';

    if (e.isOpenFailedError()) {
      return MyError('Database failed to open$context');
    }
    if (e.isDatabaseClosedError()) {
      return MyError('Database is closed$context');
    }
    if (e.isNoSuchTableError(_tableName)) {
      return MyError('Table "$_tableName" does not exist$context');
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
