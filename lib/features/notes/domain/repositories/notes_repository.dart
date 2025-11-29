// lib/features/notes/domain/repositories/notes_repository.dart
import 'package:dartz/dartz.dart';

import '../../../../core/errors/error.dart';
import '../entities/notes_entity.dart';

/// Repository interface defining all notes operations
/// Implementation will be in the data layer
abstract class NotesRepository {
  /// Save a new note
  Future<Either<MyError, void>> saveNote(NotesEntity note);

  /// Update an existing note
  Future<Either<MyError, void>> updateNote(NotesEntity note);

  /// Delete a note by ID
  Future<Either<MyError, void>> deleteNote(String notesId);

  /// Get all notes
  Future<Either<MyError, List<NotesEntity>>> getAllNotes();
}
