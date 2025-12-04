import 'package:flutter/material.dart';

import '../../../app/themes/ai_module_colors.dart';
import '../../../app/themes/ai_module_text_styles.dart';

abstract class MyAppBars {
  static PreferredSizeWidget simple(
    BuildContext context, {
    required String title,
    List<Widget>? actions,
  }) {
    return AppBar(
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: AiModuleColors.textPrimary),
        onPressed: () => Navigator.pop(context),
      ),
      centerTitle: true,
      title: Text(
        title,
        style: AiModuleTextStyles.h4.copyWith(
          color: AiModuleColors.textPrimary,
        ),
      ),
      actions: actions,
    );
  }
}
