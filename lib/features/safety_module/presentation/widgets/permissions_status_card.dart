// lib/features/safety_module/presentation/widgets/permissions_status_card.dart

import 'package:app/shared/widgets/app_buttons.dart';
import 'package:flutter/material.dart';

import '../../../../app/themes/colors.dart';
import '../../../../app/themes/text_styles.dart';
import '../../../../shared/widgets/card_widget.dart';

class PermissionsStatusCard extends StatelessWidget {
  final bool hasMicrophonePermission;
  final bool hasLocationPermission;
  final bool hasBackgroundLocationPermission;
  final VoidCallback onRequestPermissions;
  final VoidCallback onOpenSettings;

  const PermissionsStatusCard({
    super.key,
    required this.hasMicrophonePermission,
    required this.hasLocationPermission,
    required this.hasBackgroundLocationPermission,
    required this.onRequestPermissions,
    required this.onOpenSettings,
  });

  bool get allGranted =>
      hasMicrophonePermission &&
      hasLocationPermission &&
      hasBackgroundLocationPermission;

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
                  color: allGranted
                      ? MyAppColors.green.withOpacity(0.1)
                      : MyAppColors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  allGranted ? Icons.check_circle : Icons.error_outline,
                  color: allGranted ? MyAppColors.green : MyAppColors.red,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Permissions',
                  style: AppStyles.body(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 12),
          _PermissionItem(
            label: 'Microphone',
            granted: hasMicrophonePermission,
            isRequired: true,
          ),
          const SizedBox(height: 8),
          _PermissionItem(
            label: 'Location',
            granted: hasLocationPermission,
            isRequired: true,
          ),
          const SizedBox(height: 8),
          _PermissionItem(
            label: 'Background Location',
            granted: hasBackgroundLocationPermission,
            isRequired: false,
          ),
          if (!allGranted) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: AppButtons.custom(
                    height: 45,
                    onPressed: onRequestPermissions,
                    text: 'Request',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppButtons.custom(
                    height: 45,

                    onPressed: onOpenSettings,
                    text: 'Settings',
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _PermissionItem extends StatelessWidget {
  final String label;
  final bool granted;
  final bool isRequired;

  const _PermissionItem({
    required this.label,
    required this.granted,
    required this.isRequired,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          granted ? Icons.check_circle : Icons.cancel,
          color: granted ? MyAppColors.green : MyAppColors.red,
          size: 18,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: AppStyles.body4(
              color: granted ? MyAppColors.textPrimary : MyAppColors.red,
            ),
          ),
        ),
        if (!isRequired)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: MyAppColors.grey.withOpacity(0.2),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              'Optional',
              style: AppStyles.body4(color: MyAppColors.grey),
            ),
          ),
      ],
    );
  }
}
