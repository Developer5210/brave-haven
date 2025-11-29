

import 'package:flutter/material.dart';

import '../../app/themes/colors.dart';
import '../../core/constants/assets.dart';

class GradientIconButton extends StatelessWidget {
  final double? radius;
  final IconData? icon;
  final Function()? onTap;
  const GradientIconButton({super.key, this.radius, this.icon, this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height:radius ?? 55 ,
        width:radius ?? 55 ,
                // padding: EdgeInsets.all(10),
              decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(colors: [
              MyAppColors.primary,
              MyAppColors.primaryDark
              ],
              begin: AlignmentGeometry.topLeft,
              end:AlignmentGeometry.topRight,
              )
              ),
              child: Center(child: Icon(icon ?? Icons.mic_outlined ,color: MyAppColors.white,))
              ),
    );
  }
}





class CircularIconButton extends StatelessWidget {
  final double? radius;
  final IconData? icon;
  final Function()? onTap;
  final Color color;
  const CircularIconButton({super.key, this.radius, this.icon, this.onTap,required this.color});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height:radius ?? 55 ,
        width:radius ?? 55 ,
                // padding: EdgeInsets.all(10),
              decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(colors: [
              color.withValues(alpha: 0.8),
              color,
              ],
              begin: AlignmentGeometry.topLeft,
              end:AlignmentGeometry.topRight,
              )
              ),
              child: Center(child: Icon(icon ?? Icons.mic_outlined ,color: MyAppColors.white,))
              ),
    );
  }
}