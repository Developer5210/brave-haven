import 'package:app/app/themes/app_colors.dart';
import 'package:flutter/material.dart';

import '../../../../app/themes/colors.dart';
import '../../../../app/themes/text_styles.dart';

class ServiceNotReadyContent extends StatelessWidget {
  final List<String> missingRequirements;
  final VoidCallback onGoToSettings;

  const ServiceNotReadyContent({
    super.key,
    required this.missingRequirements,
    required this.onGoToSettings,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Header
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.amber.shade50,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.info_outline,
                color: Colors.amber.shade700,
                size: 18,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Setup Required',
                    style: AppStyles.body2(
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Complete setup to enable safety features',
                    style: AppStyles.body3(
                      color: MyAppColors.textGrey,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Missing Requirements
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey.shade200, width: 0.5),
            ),
            child: ListView(
              children: [
                Text(
                  'Missing Requirements (${missingRequirements.length}):',
                  style: AppStyles.body3(
                    fontWeight: FontWeight.w500,
                    color: Colors.grey.shade700,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 8),
                ...missingRequirements.map((req) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          margin: const EdgeInsets.only(top: 2),
                          width: 4,
                          height: 4,
                          decoration: BoxDecoration(
                            color: Colors.amber.shade600,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            req,
                            style: AppStyles.body3(
                              color: Colors.grey.shade700,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ],
            ),
          ),
        ),

        const SizedBox(height: 12),

        // Action Button at bottom
        SizedBox(
          width: double.infinity,
          child: TextButton(
            onPressed: onGoToSettings,
            style: TextButton.styleFrom(
              backgroundColor: MyAppColors.primary.withOpacity(0.08),
              foregroundColor: MyAppColors.primary,
              padding: const EdgeInsets.symmetric(vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.settings_outlined,
                  color: AppColors.primary,
                  size: 16,
                ),
                const SizedBox(width: 6),
                Text(
                  'Complete Setup',
                  style: AppStyles.body3(
                    fontWeight: FontWeight.w500,
                    color: AppColors.primary,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
