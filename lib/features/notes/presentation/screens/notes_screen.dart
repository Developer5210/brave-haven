// lib/features/notes/presentation/screens/notes_screen.dart
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes/route_names.dart';
import '../bloc/notes_cubit.dart';
import '../bloc/notes_state.dart';
import '../widgets/custom_floating_button.dart';
import '../widgets/empty_notes_widget.dart';
import '../widgets/note_card_widget.dart';
import '../widgets/security_setup_showcase.dart';

class NotesScreen extends StatefulWidget {
  final bool isSecret;

  const NotesScreen({super.key, required this.isSecret});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  bool _showingShowcase = false;
  bool _isPinSet = false;
  bool _isCheckingPin = true;

  @override
  void initState() {
    super.initState();
    _checkPinAndLoadNotes();
  }

  Future<void> _checkPinAndLoadNotes() async {
    // Check PIN status first
    final isPinSet = await context.read<NotesCubit>().isOriginalPinSet();

    if (mounted) {
      setState(() {
        _isPinSet = isPinSet;
        _isCheckingPin = false;
      });
    }

    // Then load notes
    _loadNotes();
  }

  void _loadNotes() {
    context.read<NotesCubit>().loadNotes(isSecret: widget.isSecret);
  }

  void _navigateToNoteDetails({required BuildContext context}) {
    // Use cached PIN status for instant response
    if (!_isPinSet) {
      _showSecuritySetupShowcase();
      return;
    }

    context.push(
      MyRouteNames.noteDetail,
      extra: {'cubit': context.read<NotesCubit>(), 'isSecret': widget.isSecret},
    );
  }

  void _navigateToNoteEdit({required BuildContext context, required note}) {
    context.push(
      MyRouteNames.noteDetail,
      extra: {
        'cubit': context.read<NotesCubit>(),
        'isSecret': widget.isSecret,
        'note': note,
      },
    );
  }

  void _showSecuritySetupShowcase() {
    if (_showingShowcase) return;

    setState(() {
      _showingShowcase = true;
    });

    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.transparent,
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, animation, secondaryAnimation) {
        return SecuritySetupShowcase(
          targetWidget: _buildAppBar(),
          title: widget.isSecret ? 'Secret Notes' : 'Notes',
          isSecret: widget.isSecret,
          onDismiss: () async {
            Navigator.of(context).pop();
            setState(() {
              _showingShowcase = false;
            });

            // Re-check PIN status after showcase dismissal
            final isPinSet = await context
                .read<NotesCubit>()
                .isOriginalPinSet();
            if (mounted) {
              setState(() {
                _isPinSet = isPinSet;
              });
            }
          },
        );
      },
    );
  }

  Widget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      automaticallyImplyLeading: false,
      title: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onLongPress: () {
          context.goNamed(MyRouteNames.pinFlow);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 80, vertical: 10),
          child: Text(
            widget.isSecret ? 'Secret Notes' : 'Notes',
            style: const TextStyle(
              color: Colors.black,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
      actions: [
        if (widget.isSecret)
          IconButton(
            icon: const Icon(Icons.exit_to_app, color: Colors.black),
            onPressed: () => context.goNamed(MyRouteNames.notes),
            tooltip: 'Exit to Normal Notes',
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(56),
        child: _buildAppBar(),
      ),
      body: BlocConsumer<NotesCubit, NotesState>(
        listener: (context, state) {
          if (state is NotesError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red.shade600,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is NotesLoading || _isCheckingPin) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF6A4C9C)),
            );
          }

          if (state is NotesLoaded) {
            if (state.notes.isEmpty) {
              return const EmptyNotesWidget();
            }

            return RefreshIndicator(
              onRefresh: () async => _loadNotes(),
              color: const Color(0xFF6A4C9C),
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: state.notes.length,
                itemBuilder: (context, index) {
                  final note = state.notes[index];
                  return NoteCardWidget(
                    note: note,
                    onTap: () =>
                        _navigateToNoteEdit(context: context, note: note),
                  );
                },
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
      floatingActionButton: CustomFabWithSos(
        onPressed: () => _navigateToNoteDetails(context: context),
      ),
    );
  }
}
