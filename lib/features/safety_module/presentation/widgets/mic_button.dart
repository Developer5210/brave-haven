// lib/features/wake_words/presentation/widgets/mic_button.dart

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
          color: MyAppColors.lightPrimary2,
        ),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Container(
            height: 240,
            width: 240,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: MyAppColors.lightPrimary,
            ),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Container(
                height: 230,
                width: 230,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [MyAppColors.primary, MyAppColors.primaryDark],
                    begin: AlignmentDirectional.topStart,
                    end: AlignmentDirectional.bottomEnd,
                  ),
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
