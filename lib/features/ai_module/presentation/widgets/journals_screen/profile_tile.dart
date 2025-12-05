// lib/features/ai_module/presentation/widgets/journals_screen/profile_tile.dart

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../../../app/themes/app_colors.dart';
import '../../../../../app/themes/app_spacings.dart';
import '../../../../../app/themes/app_text_styles.dart';
import '../../../../../core/constants/assets.dart';
import '../../../../../shared/widgets/show_image.dart';
import '../../../../interest_profiles/domain/entities/interest_profile_entity.dart';

class ProfileTile extends StatelessWidget {
  final InterestProfileEntity profile;
  final VoidCallback onTap;

  const ProfileTile({super.key, required this.profile, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacings.md),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(100),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacings.xxl,
              vertical: AppSpacings.md,
            ),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(100),
            ),
            child: Row(
              children: [
                // Avatar
                MyShowImage(
                  width: 56.0,
                  height: 56.0,
                  imagePath: profile.imageLocalPath,
                  imageUrl: profile.imageUrl,
                  imageAsset: MyAssets.interestProfileCircle,
                ),
                const SizedBox(width: AppSpacings.lg),

                // Profile name
                Expanded(
                  child: Text(
                    profile.name,
                    style: AppTextStyles.h4.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w500,
                      fontSize: 16,
                    ),
                  ),
                ),

                // Arrow icon
                Icon(
                  size: 20,
                  CupertinoIcons.arrow_right,
                  color: AppColors.textPrimary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
