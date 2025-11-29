
import 'package:app/app/themes/colors.dart';
import 'package:flutter/material.dart';

class SheetCard extends StatelessWidget {
  final Widget? child;
  const SheetCard({super.key, this.child});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top:20.0),
      child: Container(
        height: double.maxFinite,
        decoration: BoxDecoration(
        color: MyAppColors.white,
        borderRadius: BorderRadius.only(
      
        topLeft: Radius.circular(35),
        topRight: Radius.circular(35)
        )
        ),
        child: child ?? SizedBox.shrink(),
      ),
    );
  }
}