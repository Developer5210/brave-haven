import 'package:flutter/material.dart';

import '../../../app/themes/ai_module_decorations.dart';
import '../../../app/themes/ai_module_spacings.dart';

class AiIconBadge extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color backgroundColor;
  final double size;

  const AiIconBadge({
    Key? key,
    required this.icon,
    required this.iconColor,
    required this.backgroundColor,
    this.size = AiModuleSpacings.iconXXLarge,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(size * 0.25),
      decoration: AiModuleDecorations.iconContainer(
        backgroundColor: backgroundColor,
      ),
      child: Icon(icon, color: iconColor, size: size * 0.6),
    );
  }
}
