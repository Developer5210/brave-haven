// lib/features/notes/data/repositories/notes_repository_impl.dart
import 'package:dartz/dartz.dart';

import '../../../../core/errors/error.dart';
import '../../domain/entities/notes_entity.dart';
import '../../domain/repositories/notes_repository.dart';
import '../datasources/notes_local_datasource.dart';
import '../models/notes_model.dart';

class NotesRepositoryImpl implements NotesRepository {
  final NotesLocalDatasource _datasource;

  NotesRepositoryImpl(this._datasource);

  @override
  Future<Either<MyError, void>> saveNote(NotesEntity note) async {
    final model = NotesModel.fromEntity(note);
    return _datasource.save(model);
  }

  @override
  Future<Either<MyError, void>> updateNote(NotesEntity note) async {
    final model = NotesModel.fromEntity(note);
    return _datasource.update(model);
  }

  @override
  Future<Either<MyError, void>> deleteNote(String notesId) async {
    return _datasource.delete(notesId);
  }

  @override
  Future<Either<MyError, List<NotesEntity>>> getAllNotes() async {
    final result = await _datasource.getAll();

    return result.fold(
      (error) => Left(error),
      (models) => _convertModelsToEntities(models),
    );
  }

  // ========== Helper Methods ==========

  Either<MyError, List<NotesEntity>> _convertModelsToEntities(
    List<NotesModel> models,
  ) {
    final entities = <NotesEntity>[];

    for (final model in models) {
      final entityResult = model.toEntitySafe();

      // If any conversion fails, return the error immediately
      final error = entityResult.fold((err) => err, (entity) {
        entities.add(entity);
        return null;
      });

      if (error != null) return Left(error);
    }

    return Right(entities);
  }
}
