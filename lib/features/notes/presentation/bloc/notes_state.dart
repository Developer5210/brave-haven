// lib/features/notes/presentation/bloc/notes_state.dart
import '../../domain/entities/notes_entity.dart';

/// Base state for all notes-related states
abstract class NotesState {}

/// Initial state when cubit is created
class NotesInitial extends NotesState {}

/// Loading state while fetching notes
class NotesLoading extends NotesState {}

/// Success state with loaded notes
class NotesLoaded extends NotesState {
  final List<NotesEntity> notes;

  NotesLoaded(this.notes);
}

/// Error state with error message
class NotesError extends NotesState {
  final String message;

  NotesError(this.message);
}

/// State when a note is being saved
class NotesSaving extends NotesState {}

/// Success state after saving/updating a note
class NotesSaved extends NotesState {}

/// State when a note is being deleted
class NotesDeleting extends NotesState {}

/// Success state after deleting a note
class NotesDeleted extends NotesState {}
