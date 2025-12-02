// lib/features/wake_words/presentation/widgets/trusted_contacts_info.dart

import 'package:flutter/material.dart';

import '../../../../app/themes/app_styles.dart';
import '../../../../app/themes/colors.dart';
import '../../../../shared/widgets/card_widget.dart';

class TrustedContactsInfo extends StatelessWidget {
  final int count;
  final int shareableCount;
  final VoidCallback onTapRefresh;

  const TrustedContactsInfo({
    super.key,
    required this.count,
    required this.shareableCount,
    required this.onTapRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final hasShareable = shareableCount > 0;
    final allShareable = count > 0 && count == shareableCount;

    return CardWidget(
      padding: 10,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: hasShareable
                        ? MyAppColors.green.withOpacity(0.1)
                        : MyAppColors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    hasShareable ? Icons.verified_user : Icons.warning_rounded,
                    color: hasShareable ? MyAppColors.green : MyAppColors.red,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Trusted Contacts', style: AppStyles.body()),
                      const SizedBox(height: 2),
                      Text(
                        hasShareable
                            ? (allShareable
                                  ? 'All $count contacts are shareable'
                                  : '$shareableCount of $count contacts shareable')
                            : 'No shareable contacts',
                        style: AppStyles.body4(
                          color: hasShareable
                              ? MyAppColors.green
                              : MyAppColors.red,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: onTapRefresh,
                  icon: const Icon(
                    Icons.refresh_rounded,
                    color: MyAppColors.primary,
                  ),
                  tooltip: 'Refresh',
                ),
              ],
            ),
            if (!hasShareable) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: MyAppColors.red.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.info_outline,
                      size: 16,
                      color: MyAppColors.red,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Add contacts with "SOS Recipient" enabled to receive alerts',
                        style: AppStyles.body4(color: MyAppColors.red),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
