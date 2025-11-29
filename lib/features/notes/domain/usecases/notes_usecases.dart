// lib/features/notes/domain/usecases/notes_usecases.dart
import 'package:dartz/dartz.dart';

import '../../../../core/errors/error.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/notes_entity.dart';
import '../repositories/notes_repository.dart';

/// Save a new note
class SaveNoteUseCase implements MyUseCase<Either<MyError, void>, NotesEntity> {
  final NotesRepository _repository;

  SaveNoteUseCase(this._repository);

  @override
  Future<Either<MyError, void>> call({required NotesEntity param}) async {
    return _repository.saveNote(param);
  }
}

/// Update an existing note
class UpdateNoteUseCase
    implements MyUseCase<Either<MyError, void>, NotesEntity> {
  final NotesRepository _repository;

  UpdateNoteUseCase(this._repository);

  @override
  Future<Either<MyError, void>> call({required NotesEntity param}) async {
    return _repository.updateNote(param);
  }
}

/// Delete a note
class DeleteNoteUseCase implements MyUseCase<Either<MyError, void>, String> {
  final NotesRepository _repository;

  DeleteNoteUseCase(this._repository);

  @override
  Future<Either<MyError, void>> call({required String param}) async {
    return _repository.deleteNote(param);
  }
}

/// Get all notes
class GetAllNotesUseCase
    implements MyUseCase<Either<MyError, List<NotesEntity>>, void> {
  final NotesRepository _repository;

  GetAllNotesUseCase(this._repository);

  @override
  Future<Either<MyError, List<NotesEntity>>> call({required void param}) async {
    return _repository.getAllNotes();
  }
}
