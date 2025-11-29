// lib/features/settings/presentation/widgets/page_header.dart
import 'package:flutter/material.dart';

class PageHeader extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final double titleSize;

  const PageHeader({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.title,
    this.titleSize = 24,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: iconColor.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 48, color: iconColor),
        ),
        const SizedBox(height: 24),
        Text(
          title,
          style: TextStyle(
            fontSize: titleSize,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
      ],
    );
  }
}
