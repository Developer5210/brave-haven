// lib/features/safety_module/presentation/widgets/interest_profiles_status_card.dart

import 'package:flutter/material.dart';

import '../../../../app/themes/app_styles.dart';
import '../../../../app/themes/colors.dart';
import '../../../../shared/widgets/card_widget.dart';

class InterestProfilesStatusCard extends StatelessWidget {
  final int count;
  final VoidCallback onTap;

  const InterestProfilesStatusCard({
    super.key,
    required this.count,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasProfiles = count > 0;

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
                color: hasProfiles
                    ? MyAppColors.green.withOpacity(0.1)
                    : MyAppColors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                hasProfiles ? Icons.person : Icons.person_outline,
                color: hasProfiles ? MyAppColors.green : MyAppColors.red,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Interest Profiles',
                    style: AppStyles.body(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    hasProfiles
                        ? '$count profile${count > 1 ? 's' : ''} created'
                        : 'No interest profiles',
                    style: AppStyles.body4(
                      color: hasProfiles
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
