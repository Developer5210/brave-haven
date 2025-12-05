// lib/features/wake_words/presentation/widgets/recording_controls.dart

import 'package:flutter/material.dart';

import '../../../../app/themes/text_styles.dart';

class RecordingCountdownWidget extends StatelessWidget {
  final int countdown;

  const RecordingCountdownWidget({super.key, required this.countdown});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 250,
      height: 250,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.red,
        boxShadow: [
          BoxShadow(
            color: Colors.red.withValues(alpha: 0.35),
            blurRadius: 14,
            spreadRadius: 6,
          ),
        ],
      ),
      child: Center(
        child: Text(
          '$countdown',
          style: AppStyles.heading(color: Colors.white),
        ),
      ),
    );
  }
}
