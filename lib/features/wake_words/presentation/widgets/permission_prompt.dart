// lib/features/wake_words/presentation/widgets/permission_prompt.dart

import 'package:flutter/material.dart';

import '../../../../shared/widgets/button.dart';

class PermissionPromptWidget extends StatelessWidget {
  final VoidCallback onRequestPermission;

  const PermissionPromptWidget({super.key, required this.onRequestPermission});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10.0),
      child: MyButtons.basic(
        title: 'Grant Microphone',
        onPressed: onRequestPermission,
      ),
    );
  }
}
