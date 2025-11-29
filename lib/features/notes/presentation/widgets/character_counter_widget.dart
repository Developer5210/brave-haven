// lib/features/notes/presentation/widgets/character_counter_widget.dart
import 'package:flutter/material.dart';

class CharacterCounterWidget extends StatefulWidget {
  final TextEditingController controller;
  final int maxLength;

  const CharacterCounterWidget({
    super.key,
    required this.controller,
    required this.maxLength,
  });

  @override
  State<CharacterCounterWidget> createState() => _CharacterCounterWidgetState();
}

class _CharacterCounterWidgetState extends State<CharacterCounterWidget> {
  int _currentLength = 0;

  @override
  void initState() {
    super.initState();
    _currentLength = widget.controller.text.length;
    widget.controller.addListener(_updateLength);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_updateLength);
    super.dispose();
  }

  void _updateLength() {
    setState(() {
      _currentLength = widget.controller.text.length;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isOverLimit = _currentLength > widget.maxLength;
    final color = isOverLimit ? Colors.red : Colors.grey.shade600;

    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 4, bottom: 8),
          child: Text(
            '$_currentLength/${widget.maxLength}',
            style: TextStyle(
              fontSize: 12,
              color: color,
              fontWeight: isOverLimit ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ),
      ],
    );
  }
}
