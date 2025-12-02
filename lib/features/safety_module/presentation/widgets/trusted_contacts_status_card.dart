// lib/features/safety_module/presentation/widgets/trusted_contacts_status_card.dart

import 'package:flutter/material.dart';

import '../../../../app/themes/app_styles.dart';
import '../../../../app/themes/colors.dart';
import '../../../../shared/widgets/card_widget.dart';

class TrustedContactsStatusCard extends StatelessWidget {
  final int shareableCount;
  final VoidCallback onTap;

  const TrustedContactsStatusCard({
    super.key,
    required this.shareableCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasContacts = shareableCount > 0;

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
                color: hasContacts
                    ? MyAppColors.green.withOpacity(0.1)
                    : MyAppColors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                hasContacts ? Icons.contacts : Icons.contact_phone_outlined,
                color: hasContacts ? MyAppColors.green : MyAppColors.red,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Trusted Contacts',
                    style: AppStyles.body(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    hasContacts
                        ? '$shareableCount shareable contact${shareableCount > 1 ? 's' : ''}'
                        : 'No shareable contacts',
                    style: AppStyles.body4(
                      color: hasContacts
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
