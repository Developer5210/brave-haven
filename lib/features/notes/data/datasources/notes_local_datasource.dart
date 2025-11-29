// lib/features/notes/data/datasources/notes_local_datasource.dart
import 'package:dartz/dartz.dart';

import '../../../../core/errors/error.dart';
import '../models/notes_model.dart';

/// Local data source interface for notes operations
/// Handles direct database interactions
abstract class NotesLocalDatasource {
  /// Save a new note to local database
  Future<Either<MyError, void>> save(NotesModel note);

  /// Update an existing note in local database
  Future<Either<MyError, void>> update(NotesModel note);

  /// Delete a note from local database
  Future<Either<MyError, void>> delete(String notesId);

  /// Get all notes from local database
  Future<Either<MyError, List<NotesModel>>> getAll();
}
