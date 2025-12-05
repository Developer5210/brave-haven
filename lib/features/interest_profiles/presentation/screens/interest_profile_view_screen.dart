import 'package:app/app/themes/text_styles.dart';
import 'package:app/app/themes/colors.dart';
import 'package:app/core/constants/strings.dart';
import 'package:app/shared/widgets/app_bar_old.dart';
import 'package:app/shared/widgets/sheet_card.dart';
import 'package:app/shared/widgets/spaces.dart';
import 'package:flutter/material.dart';

import '../../../../core/constants/assets.dart';
import '../../../../shared/widgets/show_image.dart';
import '../../domain/entities/interest_profile_entity.dart';
import '../../domain/entities/social_link_entity.dart';

class InterestProfileViewScreen extends StatelessWidget {
  final InterestProfileEntity entity;

  const InterestProfileViewScreen({super.key, required this.entity});

  @override
  Widget build(BuildContext context) {
    final socials = entity.socialLinks;

    return Scaffold(
      appBar: AppBarWidget(title: Strings.partnerProfileDetails),
      body: SheetCard(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Center(
                  child: MyShowImage(
                    width: 100,
                    height: 100,
                    imagePath: entity.imageLocalPath,
                    imageUrl: entity.imageUrl,
                    imageAsset: MyAssets.interestProfileCircle,
                  ),
                  // child: entity.imageUrl == 'no-image-url'
                  //     ? Avatar(
                  //         initial: entity.name.isNotEmpty
                  //             ? entity.name.substring(0, 1).toUpperCase()
                  //             : '?',
                  //       )
                  //     : CustomCircularImage(
                  //         isBorder: true,
                  //         isProfile: true,
                  //         path: entity.imageUrl,
                  //         height: 100,
                  //         width: 100,
                  //       ),
                ),
                const SizedBox(height: 16),

                Center(
                  child: Text(
                    entity.name,
                    style: AppStyles.body(),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 32),

                _buildInfoRow('Phone Number:', entity.phone),
                _buildInfoRow('Email:', entity.email),
                _buildInfoRow('Gender:', entity.gender),
                _buildInfoRow('Address:', entity.address, isMultiline: true),

                if (socials.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Social media links:',
                      style: AppStyles.body2(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...socials.map((s) => _SocialMediaCard(link: s)),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(
    String label,
    String? value, {
    bool isMultiline = false,
  }) {
    if (value == null || value.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppStyles.body2(color: MyAppColors.textGrey)),
          SpaceW10(),
          Expanded(
            child: Text(
              value,
              style: AppStyles.body2(),
              maxLines: isMultiline ? 3 : 1,
              overflow: isMultiline ? TextOverflow.ellipsis : null,
            ),
          ),
        ],
      ),
    );
  }
}

class _SocialMediaCard extends StatelessWidget {
  final SocialLinkEntity link;

  const _SocialMediaCard({required this.link});

  @override
  Widget build(BuildContext context) {
    final platform = link.name;
    final iconAsset = _getIcon(platform);
    final color = _getColor(platform);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: MyAppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(
            blurRadius: 4,
            offset: const Offset(0, 2),
            spreadRadius: 0,
            color: MyAppColors.lightGrey.withValues(alpha: 0.3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.all(10),
            child: Image.asset(iconAsset, width: 28, height: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  platform,
                  style: AppStyles.body2(color: MyAppColors.primaryDark),
                ),
                const SizedBox(height: 4),
                Text(
                  link.link,
                  style: AppStyles.body3(color: color),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getIcon(String platform) {
    switch (platform) {
      case 'Instagram':
        return MyAssets.insta;
      case 'Facebook':
        return MyAssets.faceBook;
      case 'X':
        return MyAssets.x;
      case 'LinkedIn':
        return MyAssets.linkedIn;
      case 'TikTok':
        return MyAssets.tikTok;
      case 'Reddit':
        return MyAssets.redit;
      case 'Snapchat':
        return MyAssets.snapChat;
      default:
        return MyAssets.link;
    }
  }

  Color _getColor(String platform) {
    switch (platform.toLowerCase()) {
      case 'instagram':
        return const Color(0xFFE4405F);
      case 'facebook':
        return const Color(0xFF1877F2);
      case 'x':
      case 'twitter':
        return Colors.black;
      case 'linkedin':
        return const Color(0xFF0A66C2);
      case 'tiktok':
        return Colors.black;
      case 'reddit':
        return const Color(0xFFFF4500);
      case 'snapchat':
        return const Color(0xFFFFFC00);
      default:
        return Colors.grey;
    }
  }
}
