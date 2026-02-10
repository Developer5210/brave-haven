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
        text: 'Continue',
        onPressed: onRequestPermission,
      ),
    );
  }
}


// GOOGLE_MAPS_API_KEY = AIzaSyA1WS-AUMdjunkO6BH9GOwayeBksVK17Z4
// TRANSISTOR_SOFT_KEY = 3af827ec8b4a7015676959841b82e506ba0042c8a09f49c9a2333bbadcb6d143