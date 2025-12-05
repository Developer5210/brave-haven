import 'package:flutter/material.dart';

import '../../app/themes/app_colors.dart';
import '../../app/themes/app_text_styles.dart';

abstract class AppBars {
  static PreferredSizeWidget simple(
    BuildContext context, {
    required String title,
    bool scrolledUnder = false,
    List<Widget>? actions,
  }) {
    return AppBar(
      elevation: 0,
      scrolledUnderElevation: scrolledUnder ? 1 : 0,
      shadowColor: scrolledUnder
          ? AppColors.primaryLight.withValues(alpha: 0.25)
          : null,
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
        onPressed: () => Navigator.pop(context),
      ),
      centerTitle: true,
      title: Text(
        title,
        style: AppTextStyles.h4.copyWith(color: AppColors.textPrimary),
      ),
      actions: actions,
    );
  }
}
