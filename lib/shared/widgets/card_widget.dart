import 'package:flutter/material.dart';

import '../../app/themes/colors.dart';

class CardWidget extends StatelessWidget {
  final Widget? child;
  final double? height;
  final double? width;
  final double? padding;
  final Function()? onTap;
  final Color? color;
  final bool? showShadow;
  final Color? borderColor;
  final double? radius;
  final EdgeInsets? margin;

  const CardWidget({
    super.key,
    this.child,
    this.height,
    this.width,
    this.onTap,
    this.padding,
    this.margin,
    this.color,
    this.showShadow = true,
    this.borderColor,
    this.radius,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap ?? () {},
      child: Container(
        margin: margin,
        height: height,
        width: width ?? double.maxFinite,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius ?? 15),
          color: color ?? MyAppColors.white,
          border: Border.all(color: borderColor ?? Colors.transparent),

          boxShadow: showShadow == true
              ? [
                  BoxShadow(
                    color: MyAppColors.lightGrey.withValues(alpha: 0.3),
                    blurRadius: 2,
                    offset: Offset(0, 2),
                    spreadRadius: 2,
                  ),
                ]
              : [],
        ),
        child: Padding(
          padding: EdgeInsetsGeometry.all(padding ?? 20),
          child: child ?? SizedBox.shrink(),
        ),
      ),
    );
  }
}
