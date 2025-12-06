// lib/features/trusted_contacts/presentation/widgets/confirm_delete_dialog.dart

import 'package:app/shared/widgets/app_buttons.dart';
import 'package:flutter/material.dart';

import '../../../../app/themes/colors.dart';
import '../../../../app/themes/text_styles.dart';
import '../../../../core/constants/strings.dart';
import '../../../../shared/widgets/spaces.dart';

enum DialogType { save, stop, delete }

class AppConfirmationDialog extends StatelessWidget {
  const AppConfirmationDialog({super.key, required this.type});

  final DialogType type;

  @override
  Widget build(BuildContext context) {
    final word = type == DialogType.save
        ? 'Save Recording'
        : type == DialogType.stop
        ? 'Stop Safety Service'
        : 'Delete Confirmation';
    return AlertDialog(
      backgroundColor: MyAppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadiusGeometry.circular(15),
      ),
      title: Padding(
        padding: const EdgeInsets.only(top: 20),
        child: Text(
          word,
          style: AppStyles.subHeading2(),
          textAlign: TextAlign.center,
        ),
      ),
      content: SizedBox(
        width: 280,
        child: Text(
          type == DialogType.save
              ? 'This will stop the current recording and save it. Do you want to continue?'
              : type == DialogType.stop
              ? 'Are you sure you want to stop safety service?'
              : "Are you sure to delete this?",
          style: AppStyles.body3(),
          textAlign: TextAlign.center,
        ),
      ),
      actions: [
        Row(
          children: [
            Flexible(
              child: AppButtons.custom(
                height: 45,
                isOutlined: true,
                text: Strings.cancel,
                padding: EdgeInsets.zero,
                onPressed: () => Navigator.pop(context, false),
              ),
            ),
            SpaceW10(),
            Flexible(
              child: AppButtons.custom(
                height: 45,
                padding: EdgeInsets.zero,
                text: type == DialogType.delete ? 'Delete' : 'Stop',
                onPressed: () => Navigator.pop(context, true),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
