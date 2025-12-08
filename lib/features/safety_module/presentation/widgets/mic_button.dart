// lib/features/wake_words/presentation/widgets/mic_button.dart

import 'package:app/app/themes/app_colors.dart';
import 'package:flutter/material.dart';

import '../../../../app/themes/colors.dart';

class MicButton extends StatelessWidget {
  final Function()? onTap;

  const MicButton({super.key, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 250,
        width: 250,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.primaryLight.withValues(alpha: 0.50),
        ),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Container(
            height: 240,
            width: 240,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.primaryLight,
            ),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Container(
                height: 230,
                width: 230,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primary,
                ),
                child: const Icon(
                  Icons.mic_outlined,
                  size: 80,
                  color: MyAppColors.white,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
