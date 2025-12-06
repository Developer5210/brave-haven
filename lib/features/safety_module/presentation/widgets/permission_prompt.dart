//

import 'package:app/shared/widgets/app_buttons.dart';
import 'package:flutter/material.dart';

class PermissionPromptWidget extends StatelessWidget {
  final VoidCallback onRequestPermission;

  const PermissionPromptWidget({super.key, required this.onRequestPermission});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10.0),
      child: AppButtons.custom(
        text: 'Grant Microphone',
        onPressed: onRequestPermission,
      ),
    );
  }
}
