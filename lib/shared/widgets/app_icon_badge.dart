import 'package:flutter/material.dart';

import '../../app/themes/app_decorations.dart';
import '../../app/themes/app_spacings.dart';

class AppIconBadge extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color backgroundColor;
  final double size;

  const AppIconBadge({
    Key? key,
    required this.icon,
    required this.iconColor,
    required this.backgroundColor,
    this.size = AppSpacings.iconXXLarge,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(size * 0.25),
      decoration: AppDecorations.iconContainer(
        backgroundColor: backgroundColor,
      ),
      child: Icon(icon, color: iconColor, size: size * 0.6),
    );
  }
}
