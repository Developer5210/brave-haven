// lib/features/notes/presentation/screens/note_details_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../../../app/themes/app_colors.dart';
import '../../domain/entities/notes_entity.dart';
import '../bloc/notes_cubit.dart';
import '../widgets/character_counter_widget.dart';

class NoteDetailsScreen extends StatefulWidget {
  final bool isSecret;
  final NotesEntity? note;

  const NoteDetailsScreen({super.key, required this.isSecret, this.note});

  @override
  State<NoteDetailsScreen> createState() => _NoteDetailsScreenState();
}

class _NoteDetailsScreenState extends State<NoteDetailsScreen> {
  late TextEditingController _titleController;
  late TextEditingController _detailController;

  static const int _maxTitleLength = 100;
  static const int _maxDetailLength = 2000;

  bool get _isEditMode => widget.note != null;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.note?.title ?? '');
    _detailController = TextEditingController(text: widget.note?.detail ?? '');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _detailController.dispose();
    super.dispose();
  }

  void _saveNote() {
    final title = _titleController.text.trim();
    final detail = _detailController.text.trim();

    if (title.isEmpty || detail.isEmpty) {
      _showSnackBar('Please fill all fields');
      return;
    }

    if (title.length > _maxTitleLength) {
      _showSnackBar('Title is too long (max $_maxTitleLength characters)');
      return;
    }

    if (detail.length > _maxDetailLength) {
      _showSnackBar('Detail is too long (max $_maxDetailLength characters)');
      return;
    }

    final note = NotesEntity(
      notesId: widget.note?.notesId ?? const Uuid().v4(),
      userId: widget.note?.userId ?? 'user-id',
      title: title,
      detail: detail,
      isSecret: widget.isSecret,
      isSynced: false,
      lastModifiedAt: DateTime.now(),
      syncError: null,
    );

    if (_isEditMode) {
      context.read<NotesCubit>().updateNote(note);
    } else {
      context.read<NotesCubit>().saveNote(note);
    }

    Navigator.of(context).pop();
  }

  void _deleteNote() {
    if (!_isEditMode) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Note'),
        content: const Text('Are you sure you want to delete this note?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              context.read<NotesCubit>().deleteNote(
                widget.note!.notesId,
                widget.isSecret,
              );
              Navigator.of(context).pop();
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          _isEditMode ? 'Edit Note' : 'New Note',
          style: const TextStyle(color: Colors.white),
        ),
        actions: [
          if (_isEditMode)
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.white),
              onPressed: _deleteNote,
              tooltip: 'Delete Note',
            ),
          IconButton(
            icon: const Icon(Icons.check, color: Colors.white),
            onPressed: _saveNote,
            tooltip: 'Save Note',
          ),
        ],
      ),
      body: Container(
        margin: const EdgeInsets.only(top: 16),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              // Title Field
              TextField(
                controller: _titleController,
                maxLength: _maxTitleLength,
                decoration: InputDecoration(
                  hintText: 'Title',
                  hintStyle: TextStyle(color: Colors.grey.shade400),
                  border: InputBorder.none,
                  counterText: '',
                ),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),

              // Title Character Counter
              CharacterCounterWidget(
                controller: _titleController,
                maxLength: _maxTitleLength,
              ),

              const Divider(),

              // Detail Field
              Expanded(
                child: TextField(
                  controller: _detailController,
                  maxLength: _maxDetailLength,
                  decoration: InputDecoration(
                    hintText: 'Write your note here...',
                    hintStyle: TextStyle(color: Colors.grey.shade400),
                    border: InputBorder.none,
                    counterText: '',
                  ),
                  style: const TextStyle(fontSize: 16, color: Colors.black),
                  maxLines: null,
                  expands: true,
                  textAlignVertical: TextAlignVertical.top,
                ),
              ),

              // Detail Character Counter
              CharacterCounterWidget(
                controller: _detailController,
                maxLength: _maxDetailLength,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
