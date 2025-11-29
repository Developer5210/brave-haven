// lib/features/wake_words/presentation/widgets/permission_status_widget.dart

import 'package:flutter/material.dart';

import '../../../../app/themes/app_styles.dart';
import '../../../../app/themes/colors.dart';

class PermissionStatusWidget extends StatelessWidget {
  final String label;
  final bool granted;

  const PermissionStatusWidget({
    super.key,
    required this.label,
    required this.granted,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(label, style: AppStyles.body2())),
        const SizedBox(width: 8),
        Icon(
          granted ? Icons.check_circle_outline : Icons.info_outline,
          size: 20,
          color: granted ? MyAppColors.green : MyAppColors.red,
        ),
      ],
    );
  }
}
