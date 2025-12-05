// lib/shared/widgets/common/app_avatar.dart

import 'package:flutter/material.dart';

import '../../../app/themes/app_colors.dart';
import '../../../app/themes/app_text_styles.dart';

class AppAvatar extends StatelessWidget {
  final String name;
  final String? imageUrl;
  final String? imagePath;
  final double size;
  final Color? backgroundColor;
  final Color? textColor;
  final Widget? badge;
  final VoidCallback? onTap;

  const AppAvatar({
    Key? key,
    required this.name,
    this.imageUrl,
    this.imagePath,
    this.size = 56,
    this.backgroundColor,
    this.textColor,
    this.badge,
    this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final initial = name.isNotEmpty ? name[0].toUpperCase() : '?';
    final bgColor = backgroundColor ?? AppColors.primaryLight;
    final txtColor = textColor ?? Colors.white;

    return GestureDetector(
      onTap: onTap,
      child: Stack(
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(shape: BoxShape.circle, color: bgColor),
            child: imagePath != null || imageUrl != null
                ? ClipOval(
                    child: Image.network(
                      imageUrl ?? imagePath!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                          _buildInitial(initial, txtColor),
                    ),
                  )
                : _buildInitial(initial, txtColor),
          ),
          if (badge != null) Positioned(right: 0, bottom: 0, child: badge!),
        ],
      ),
    );
  }

  Widget _buildInitial(String initial, Color color) {
    return Center(
      child: Text(
        initial,
        style: AppTextStyles.h3.copyWith(color: color, fontSize: size * 0.4),
      ),
    );
  }
}
