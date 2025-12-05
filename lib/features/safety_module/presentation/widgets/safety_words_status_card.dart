//

import 'package:flutter/material.dart';

import '../../../../app/themes/text_styles.dart';
import '../../../../app/themes/colors.dart';
import '../../../../shared/widgets/card_widget.dart';

class SafetyWordsStatusCard extends StatelessWidget {
  final int count;
  final VoidCallback onTap;

  const SafetyWordsStatusCard({
    super.key,
    required this.count,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasSafetyWords = count > 0;

    return CardWidget(
      radius: 12.0,
      onTap: onTap,
      padding: 16,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: hasSafetyWords
                  ? MyAppColors.green.withValues(alpha: 0.1)
                  : MyAppColors.red.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              hasSafetyWords ? Icons.mic : Icons.mic_off,
              color: hasSafetyWords ? MyAppColors.green : MyAppColors.red,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Safety Words',
                  style: AppStyles.body(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Text(
                  hasSafetyWords
                      ? '$count safety word${count > 1 ? 's' : ''} recorded'
                      : 'No safety words recorded',
                  style: AppStyles.body4(
                    color: hasSafetyWords
                        ? MyAppColors.textPrimary
                        : MyAppColors.red,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.arrow_forward_ios,
            size: 16,
            color: MyAppColors.grey,
          ),
        ],
      ),
    );
  }
}
