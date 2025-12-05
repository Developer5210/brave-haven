// lib/features/settings/presentation/widgets/settings_tile.dart
import 'package:flutter/material.dart';

import '../../../../app/themes/text_styles.dart';
import '../../../../core/constants/assets.dart';
import '../../../../shared/widgets/card_widget.dart';

class SettingsTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool isDestructive;

  const SettingsTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    return CardWidget(
      onTap: onTap,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppStyles.body().copyWith(
                    color: isDestructive ? Colors.red.shade700 : Colors.black,
                    fontWeight: isDestructive
                        ? FontWeight.w600
                        : FontWeight.normal,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: AppStyles.body3().copyWith(
                    color: isDestructive
                        ? Colors.red.shade400
                        : Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
          Image.asset(MyAssets.arrowRight),
        ],
      ),
    );
  }
}
