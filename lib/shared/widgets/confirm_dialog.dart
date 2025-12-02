import 'package:app/app/themes/app_styles.dart';
import 'package:app/shared/widgets/button.dart';
import 'package:app/shared/widgets/spaces.dart';
import 'package:flutter/material.dart';

import '../../../../app/themes/colors.dart';
import '../../../../core/constants/strings.dart';

class ConfirmDialog extends StatelessWidget {
  final String title;
  final String message;
  final String confirmText;
  final Color confirmColor;
  final VoidCallback? onConfirm;

  const ConfirmDialog({
    super.key,
    required this.title,
    required this.message,
    this.confirmText = 'Confirm',
    required this.confirmColor,
    this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: MyAppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadiusGeometry.circular(15),
      ),
      title: Padding(
        padding: const EdgeInsets.only(top: 20.0),
        child: Text(
          title,
          style: AppStyles.subHeading2(),
          textAlign: TextAlign.center,
        ),
      ),
      content: SizedBox(
        width: 280,
        child: Text(
          message,
          style: AppStyles.body3(),
          textAlign: TextAlign.center,
        ),
      ),
      insetPadding: const EdgeInsets.symmetric(horizontal: 8),

      // contentPadding: const EdgeInsets.all(16),
      actions: [
        Row(
          children: [
            Flexible(
              child: MyButtons.outline(
                height: 45,
                title: Strings.cancel,
                textColor: MyAppColors.textLight,
                borderColor: MyAppColors.textLight,
                onPressed: () => Navigator.pop(context, false),
              ),
            ),
            SpaceW10(),
            Flexible(
              child: MyButtons.outline(
                height: 45,
                title: confirmText,
                textColor: MyAppColors.white,
                borderColor: MyAppColors.red,
                fillColor: MyAppColors.red,
                onPressed: () {
                  if (onConfirm != null) onConfirm!();
                  Navigator.pop(context, true);
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}
