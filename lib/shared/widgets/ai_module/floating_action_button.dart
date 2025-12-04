import 'package:flutter/material.dart';

import '../../../app/themes/ai_module_colors.dart';
import '../../../app/themes/ai_module_decorations.dart';
import '../../../app/themes/ai_module_spacings.dart';

class AiFloatingButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;
  final bool isSecondary;

  const AiFloatingButton({
    Key? key,
    required this.icon,
    required this.onPressed,
    this.isSecondary = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: isSecondary ? null : AiModuleColors.primaryGradient,
        color: isSecondary ? AiModuleColors.primaryLight : null,
        shape: BoxShape.circle,
        boxShadow: AiModuleDecorations.floatingButtonShadow,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(1000),
          child: Padding(
            padding: const EdgeInsets.all(AiModuleSpacings.md),
            child: Icon(
              icon,
              color: Colors.white,
              size: AiModuleSpacings.iconLarge,
            ),
          ),
        ),
      ),
    );
  }
}
