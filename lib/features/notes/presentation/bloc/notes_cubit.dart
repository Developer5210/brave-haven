// lib/features/notes/presentation/bloc/notes_cubit.dart
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../security/domain/usecases/pin_usecases.dart';
import '../../domain/entities/notes_entity.dart';
import '../../domain/usecases/notes_usecases.dart';
import 'notes_state.dart';

class NotesCubit extends Cubit<NotesState> {
  final GetAllNotesUseCase _getAllNotesUseCase;
  final SaveNoteUseCase _saveNoteUseCase;
  final UpdateNoteUseCase _updateNoteUseCase;
  final DeleteNoteUseCase _deleteNoteUseCase;
  final IsOriginalPinSetUseCase _isOriginalPinSetUseCase;

  NotesCubit({
    required GetAllNotesUseCase getAllNotesUseCase,
    required SaveNoteUseCase saveNoteUseCase,
    required UpdateNoteUseCase updateNoteUseCase,
    required DeleteNoteUseCase deleteNoteUseCase,
    required IsOriginalPinSetUseCase isOriginalPinSetUseCase,
  }) : _getAllNotesUseCase = getAllNotesUseCase,
       _saveNoteUseCase = saveNoteUseCase,
       _updateNoteUseCase = updateNoteUseCase,
       _deleteNoteUseCase = deleteNoteUseCase,
       _isOriginalPinSetUseCase = isOriginalPinSetUseCase,
       super(NotesInitial());

  /// Check if original PIN is set up (for security verification)
  Future<bool> isOriginalPinSet() async {
    return await _isOriginalPinSetUseCase.call(param: null);
  }

  /// Load all notes and filter by secret status
  Future<void> loadNotes({required bool isSecret}) async {
    emit(NotesLoading());

    final result = await _getAllNotesUseCase.call(param: null);

    result.fold((error) => emit(NotesError(error.message)), (allNotes) {
      final filteredNotes = allNotes
          .where((note) => note.isSecret == isSecret)
          .toList();
      emit(NotesLoaded(filteredNotes));
    });
  }

  /// Save a new note
  Future<void> saveNote(NotesEntity note) async {
    emit(NotesSaving());

    final result = await _saveNoteUseCase.call(param: note);

    result.fold((error) => emit(NotesError(error.message)), (_) async {
      emit(NotesSaved());
      await loadNotes(isSecret: note.isSecret);
    });
  }

  /// Update an existing note
  Future<void> updateNote(NotesEntity note) async {
    emit(NotesSaving());

    final result = await _updateNoteUseCase.call(param: note);

    result.fold((error) => emit(NotesError(error.message)), (_) async {
      emit(NotesSaved());
      await loadNotes(isSecret: note.isSecret);
    });
  }

  /// Delete a note
  Future<void> deleteNote(String notesId, bool isSecret) async {
    emit(NotesDeleting());

    final result = await _deleteNoteUseCase.call(param: notesId);

    result.fold((error) => emit(NotesError(error.message)), (_) async {
      emit(NotesDeleted());
      await loadNotes(isSecret: isSecret);
    });
  }
}
