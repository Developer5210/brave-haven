// lib/features/notes/presentation/widgets/empty_notes_widget.dart
import 'package:flutter/material.dart';

class EmptyNotesWidget extends StatelessWidget {
  final String title;
  final String subtitle;
  final Color? primaryColor;

  const EmptyNotesWidget({
    super.key,
    this.title = 'No notes yet',
    this.subtitle = 'Start writing your thoughts,\nreminders, or lists here.',
    this.primaryColor,
  });

  Color get _primaryColor => primaryColor ?? const Color(0xFF6A4C9C);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              border: Border.all(color: _primaryColor, width: 2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.add, size: 40, color: _primaryColor),
          ),
          const SizedBox(height: 24),
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14, color: Colors.black54),
          ),
        ],
      ),
    );
  }
}
