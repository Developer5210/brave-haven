import 'package:flutter/material.dart';

import '../../app/themes/colors.dart';
import '../../core/constants/assets.dart';

class EditDeleteBn extends StatelessWidget {
  final bool? isDelete;
  final bool? isView;
  final Function()? onTap;
  const EditDeleteBn({super.key, this.isDelete, this.onTap, this.isView});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 40,
        width: 45,
        // padding: EdgeInsets.symmetric(horizontal: 15, vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: isDelete == true
              ? MyAppColors.red.withValues(alpha: 0.2)
              : isView == true
              ? MyAppColors.blue.withValues(alpha: 0.2)
              : MyAppColors.yellow.withValues(alpha: 0.2),
        ),
        child: Image.asset(
          isDelete == true
              ? MyAssets.delete
              : isView == true
              ? MyAssets.view
              : MyAssets.edit,
          scale: 1.2,
        ),
      ),
    );
  }
}
