import 'package:app/app/themes/app_styles.dart';
import 'package:flutter/material.dart';

import '../../../../app/themes/colors.dart' show MyAppColors;
import '../../../../core/constants/assets.dart';

class SocialChip extends StatelessWidget {
  final String name;
  final String link;

  const SocialChip({super.key, required this.name, required this.link});

  @override
  Widget build(BuildContext context) {
    final color = _platformColor(name);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: MyAppColors.themeLightGrey,
        borderRadius: BorderRadius.circular(999),
        // border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [

          Image.asset(_platformIcon(name),scale: 4,),

          // Icon(_platformIcon(name), size: 14, color: color),
          const SizedBox(width: 6),
          Text(
              name,
              style: AppStyles.body4(color: color)
          ),
        ],
      ),
    );
  }

  static String _platformIcon(String name) {
    switch (name) {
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

  static Color _platformColor(String name) {
    switch (name.toLowerCase()) {
      case 'facebook':
        return const Color(0xFF1877F2);
      case 'instagram':
        return const Color(0xFFE1306C);
      case 'linkedin':
        return const Color(0xFF0A66C2);
      case 'x':
      case 'twitter':
        return const Color(0xFF000000);
      case 'tiktok':
        return const Color(0xFF010101);
      case 'youtube':
        return const Color(0xFFFF0000);
      case 'github':
        return const Color(0xFF24292E);
      default:
        return const Color(0xFF6366F1);
    }
  }
}