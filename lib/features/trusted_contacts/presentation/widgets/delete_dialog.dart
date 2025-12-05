// lib/features/trusted_contacts/presentation/widgets/confirm_delete_dialog.dart

import 'package:flutter/material.dart';

import '../../../../app/themes/colors.dart';
import '../../../../app/themes/text_styles.dart';
import '../../../../core/constants/strings.dart';
import '../../../../shared/widgets/button.dart';
import '../../../../shared/widgets/spaces.dart';

class ConfirmDeleteDialog extends StatelessWidget {
  const ConfirmDeleteDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: MyAppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadiusGeometry.circular(15),
      ),
      title: Padding(
        padding: const EdgeInsets.only(top: 20),
        child: Text(
          'Delete Trusted Contact',
          style: AppStyles.subHeading2(),
          textAlign: TextAlign.center,
        ),
      ),
      content: SizedBox(
        width: 280,
        child: Text(
          'Do you want to delete this trusted contact?',
          style: AppStyles.body3(),
          textAlign: TextAlign.center,
        ),
      ),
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
                title: 'Delete',
                textColor: MyAppColors.white,
                borderColor: MyAppColors.red,
                fillColor: MyAppColors.red,
                onPressed: () => Navigator.pop(context, true),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
