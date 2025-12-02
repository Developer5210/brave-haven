// lib/features/safety_module/presentation/widgets/service_readiness_card.dart

import 'package:flutter/material.dart';

import '../../../../app/themes/app_styles.dart';
import '../../../../app/themes/colors.dart';
import '../../../../shared/widgets/button.dart';
import '../../../../shared/widgets/card_widget.dart';

class ServiceReadinessCard extends StatelessWidget {
  final List<String> missingRequirements;
  final VoidCallback onGoToSettings;

  const ServiceReadinessCard({
    super.key,
    required this.missingRequirements,
    required this.onGoToSettings,
  });

  @override
  Widget build(BuildContext context) {
    return CardWidget(
      padding: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: MyAppColors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.error_outline,
                  color: MyAppColors.red,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Requirements Not Met',
                  style: AppStyles.body(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1),
          const SizedBox(height: 16),
          Text(
            'Complete the following requirements to start the service:',
            style: AppStyles.body3(),
          ),
          const SizedBox(height: 12),
          ...missingRequirements.map(
            (requirement) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.close, size: 18, color: MyAppColors.red),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      requirement,
                      style: AppStyles.body4(color: MyAppColors.textPrimary),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          MyButtons.basic(
            height: 50,
            onPressed: onGoToSettings,
            title: 'Go to Settings',
          ),
        ],
      ),
    );
  }
}
