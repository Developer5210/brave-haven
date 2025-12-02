// lib/features/safety_module/presentation/widgets/wake_words_status_card.dart

import 'package:flutter/material.dart';

import '../../../../app/themes/app_styles.dart';
import '../../../../app/themes/colors.dart';
import '../../../../shared/widgets/card_widget.dart';

class WakeWordsStatusCard extends StatelessWidget {
  final int count;
  final VoidCallback onTap;

  const WakeWordsStatusCard({
    super.key,
    required this.count,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasWakeWords = count > 0;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: CardWidget(
        padding: 16,
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: hasWakeWords
                    ? MyAppColors.green.withOpacity(0.1)
                    : MyAppColors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                hasWakeWords ? Icons.mic : Icons.mic_off,
                color: hasWakeWords ? MyAppColors.green : MyAppColors.red,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Wake Words',
                    style: AppStyles.body(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    hasWakeWords
                        ? '$count wake word${count > 1 ? 's' : ''} recorded'
                        : 'No wake words recorded',
                    style: AppStyles.body4(
                      color: hasWakeWords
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
      ),
    );
  }
}
