import 'package:flutter/material.dart';

import '../../../app/themes/ai_module_colors.dart';
import '../../../app/themes/ai_module_spacings.dart';
import '../../../app/themes/ai_module_text_styles.dart';

class AiStatBadge extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color? backgroundColor;
  final Color? borderColor;
  final Color? iconColor;
  final Color? textColor;

  const AiStatBadge({
    Key? key,
    required this.icon,
    required this.text,
    this.backgroundColor,
    this.borderColor,
    this.iconColor,
    this.textColor,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final bgColor = backgroundColor ?? AiModuleColors.messageBadgeBg;
    final bColor = borderColor ?? AiModuleColors.messageBadgeBg;
    final iColor = iconColor ?? AiModuleColors.messageBadgeText;
    final tColor = textColor ?? AiModuleColors.messageBadgeText;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AiModuleSpacings.lg,
        vertical: AiModuleSpacings.sm,
      ),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: bColor, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: AiModuleSpacings.iconSmall, color: iColor),
          const SizedBox(width: AiModuleSpacings.sm),
          Text(
            text,
            style: AiModuleTextStyles.label.copyWith(
              color: tColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
