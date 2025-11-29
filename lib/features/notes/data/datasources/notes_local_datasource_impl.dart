// lib/features/notes/data/datasources/notes_local_datasource_impl.dart
import 'package:dartz/dartz.dart';
import 'package:sqflite/sqflite.dart';

import '../../../../core/database_helper.dart';
import '../../../../core/errors/error.dart';
import '../models/notes_model.dart';
import 'notes_local_datasource.dart';

class NotesLocalDatasourceImpl implements NotesLocalDatasource {
  final DatabaseHelper _databaseHelper;

  static const String _tableName = 'notes';

  NotesLocalDatasourceImpl(this._databaseHelper);

  Database? _db;

  Future<Database> _getDatabase() async {
    _db ??= await _databaseHelper.database;
    return _db!;
  }

  @override
  Future<Either<MyError, void>> save(NotesModel note) async {
    try {
      final db = await _getDatabase();

      final validationError = note.validate();
      if (validationError != null) return Left(validationError);

      // Check if note already exists
      final existing = await db.query(
        _tableName,
        where: 'notes_id = ?',
        whereArgs: [note.notesId],
        limit: 1,
      );

      if (existing.isNotEmpty) {
        return Left(MyError('Note already exists'));
      }

      final data = note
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
      return Left(MyError('Failed to save note: $e'));
    }
  }

  @override
  Future<Either<MyError, void>> update(NotesModel note) async {
    try {
      final db = await _getDatabase();

      final validationError = note.validate();
      if (validationError != null) return Left(validationError);

      // Ensure note exists
      final existing = await db.query(
        _tableName,
        where: 'notes_id = ?',
        whereArgs: [note.notesId],
        limit: 1,
      );

      if (existing.isEmpty) {
        return Left(MyError('Note not found'));
      }

      final data = note
          .copyWith(
            lastModifiedAt: DateTime.now(),
            isSynced: false,
            syncError: null,
          )
          .toJson();

      final count = await db.update(
        _tableName,
        data,
        where: 'notes_id = ?',
        whereArgs: [note.notesId],
        conflictAlgorithm: ConflictAlgorithm.abort,
      );

      if (count == 0) {
        return Left(MyError('Update affected 0 rows'));
      }

      return const Right(null);
    } on DatabaseException catch (e) {
      return Left(_mapDatabaseError(e, 'update'));
    } catch (e) {
      return Left(MyError('Failed to update note: $e'));
    }
  }

  @override
  Future<Either<MyError, void>> delete(String notesId) async {
    try {
      final db = await _getDatabase();

      final count = await db.delete(
        _tableName,
        where: 'notes_id = ?',
        whereArgs: [notesId],
      );

      if (count == 0) {
        return Left(MyError('Note not found'));
      }

      return const Right(null);
    } on DatabaseException catch (e) {
      return Left(_mapDatabaseError(e, 'delete'));
    } catch (e) {
      return Left(MyError('Failed to delete note: $e'));
    }
  }

  @override
  Future<Either<MyError, List<NotesModel>>> getAll() async {
    try {
      final db = await _getDatabase();

      final rows = await db.query(_tableName, orderBy: 'last_modified_at DESC');

      final notes = rows.map((json) => NotesModel.fromJson(json)).toList();
      return Right(notes);
    } on DatabaseException catch (e) {
      return Left(_mapDatabaseError(e, 'getAll'));
    } catch (e) {
      return Left(MyError('Failed to get all notes: $e'));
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
