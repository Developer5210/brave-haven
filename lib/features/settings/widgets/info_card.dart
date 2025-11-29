// lib/features/settings/presentation/widgets/info_card.dart
import 'package:flutter/material.dart';

class InfoCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color backgroundColor;
  final Color borderColor;
  final String? title;
  final Color? titleColor;
  final String? message;
  final Color? textColor;
  final List<Widget>? children;

  const InfoCard({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.backgroundColor,
    required this.borderColor,
    this.title,
    this.titleColor,
    this.message,
    this.textColor,
    this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null)
            Row(
              children: [
                Icon(icon, color: iconColor, size: 20),
                const SizedBox(width: 8),
                Text(
                  title!,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: titleColor ?? Colors.black,
                  ),
                ),
              ],
            ),
          if (title != null && (message != null || children != null))
            const SizedBox(height: 12),
          if (message != null)
            Row(
              children: [
                if (title == null) ...[
                  Icon(icon, color: iconColor, size: 20),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: Text(
                    message!,
                    style: TextStyle(
                      fontSize: 13,
                      color: textColor ?? Colors.black,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          if (children != null) ...children!,
        ],
      ),
    );
  }
}
