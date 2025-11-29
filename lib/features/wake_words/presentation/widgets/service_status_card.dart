// lib/features/wake_words/presentation/widgets/service_status_card.dart

import 'package:flutter/material.dart';

import '../../../../app/themes/app_styles.dart';
import '../../../../shared/widgets/card_widget.dart';

class ServiceStatusCard extends StatelessWidget {
  final bool isRunning;
  final String profileName;
  final String remainingTime;

  const ServiceStatusCard({
    super.key,
    required this.isRunning,
    required this.profileName,
    required this.remainingTime,
  });

  @override
  Widget build(BuildContext context) {
    return CardWidget(
      padding: 10,
      color: isRunning ? Colors.green.shade50 : Colors.grey.shade50,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.fiber_manual_record,
                color: isRunning ? Colors.green : Colors.grey,
                size: 12,
              ),
              const SizedBox(width: 8),
              Text(
                isRunning ? 'Service Running' : 'Service Stopped',
                style: AppStyles.body(),
              ),
            ],
          ),
          if (isRunning) ...[
            const SizedBox(height: 8),
            Text('Profile: $profileName', style: AppStyles.body2()),
            const SizedBox(height: 4),
            Text('Remaining: $remainingTime', style: AppStyles.body2()),
          ],
        ],
      ),
    );
  }
}
