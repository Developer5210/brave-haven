// lib/features/safety_module/presentation/widgets/service_running_card.dart

import 'package:flutter/material.dart';

import '../../../../app/themes/app_styles.dart';
import '../../../../app/themes/colors.dart';
import '../../../../shared/widgets/card_widget.dart';
import '../../constants/safety_constants.dart';

class ServiceRunningCard extends StatelessWidget {
  final String profileName;
  final String remainingTime;
  final int ttlMinutes;

  const ServiceRunningCard({
    super.key,
    required this.profileName,
    required this.remainingTime,
    required this.ttlMinutes,
  });

  @override
  Widget build(BuildContext context) {
    return CardWidget(
      padding: 16,
      color: Colors.green.shade50,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.green,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.green.withOpacity(0.3),
                      blurRadius: 8,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.fiber_manual_record,
                  color: Colors.white,
                  size: 16,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Service Running',
                  style: AppStyles.body(
                    fontWeight: FontWeight.w600,
                    color: Colors.green.shade900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, color: Colors.green),
          const SizedBox(height: 16),

          // Profile info
          _InfoRow(
            icon: Icons.person_outline,
            label: 'Active Profile',
            value: profileName,
          ),

          const SizedBox(height: 12),

          // Duration info
          _InfoRow(
            icon: Icons.schedule,
            label: 'Duration',
            value:
                SafetyConstants.ttlLabels[ttlMinutes] ?? '$ttlMinutes minutes',
          ),

          const SizedBox(height: 12),

          // Remaining time
          _InfoRow(
            icon: Icons.timer_outlined,
            label: 'Remaining',
            value: remainingTime,
            valueColor: Colors.green.shade700,
            valueBold: true,
          ),

          const SizedBox(height: 16),

          // Info message
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.green.shade100,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline, size: 16, color: Colors.green),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Service will automatically stop when time expires',
                    style: AppStyles.body4(color: Colors.green.shade900),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;
  final bool valueBold;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
    this.valueBold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: MyAppColors.grey),
        const SizedBox(width: 8),
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: AppStyles.body3(color: MyAppColors.grey)),
              Text(
                value,
                style: AppStyles.body3(
                  color: valueColor ?? MyAppColors.textPrimary,
                  fontWeight: valueBold ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
