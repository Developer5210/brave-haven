import 'package:flutter/material.dart';

import '../../../../../app/themes/ai_module_colors.dart';
import '../../../../../app/themes/ai_module_decorations.dart';
import '../../../../../app/themes/ai_module_spacings.dart';
import '../../../../../app/themes/ai_module_text_styles.dart';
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
      padding: const EdgeInsets.only(bottom: AiModuleSpacings.md),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: AiModuleDecorations.radiusLarge,
          child: Container(
            padding: const EdgeInsets.all(AiModuleSpacings.lg),
            decoration: AiModuleDecorations.card,
            child: Row(
              children: [
                // Avatar
                MyShowImage(
                  imagePath: profile.imageLocalPath,
                  imageUrl: profile.imageUrl,
                  imageAsset: MyAssets.interestProfileCircle,
                ),
                const SizedBox(width: AiModuleSpacings.md),

                // Profile info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(profile.name, style: AiModuleTextStyles.h4),
                      if (profile.gender.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(
                            top: AiModuleSpacings.xs,
                          ),
                          child: Text(
                            profile.gender,
                            style: AiModuleTextStyles.caption,
                          ),
                        ),
                    ],
                  ),
                ),

                // Arrow icon
                Container(
                  padding: const EdgeInsets.all(AiModuleSpacings.xs),
                  decoration: BoxDecoration(
                    color: AiModuleColors.primary.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: AiModuleSpacings.iconSmall,
                    color: AiModuleColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
