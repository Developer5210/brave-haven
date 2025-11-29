// user_card_widget.dart
import 'package:flutter/material.dart';

import '../../../../app/themes/app_styles.dart';
import '../../../../app/themes/colors.dart';
import '../../../../core/constants/assets.dart';
import '../../../../shared/widgets/card_widget.dart';
import '../../../../shared/widgets/show_image.dart';
import '../../../../shared/widgets/spaces.dart';

class UserCard3FlagsWidget extends StatelessWidget {
  final String? imageUrl, imageLocalPath;
  final String name;
  final int greenCount;
  final int neutralCount;
  final int redCount;
  final bool isPositive;
  final int? percent; // Nullable now

  const UserCard3FlagsWidget({
    super.key,
    required this.imageUrl,
    required this.imageLocalPath,
    required this.name,
    required this.greenCount,
    required this.neutralCount,
    required this.redCount,
    required this.isPositive,
    required this.percent,
  });

  @override
  Widget build(BuildContext context) {
    final Color ok = MyAppColors.lightGreen;
    final Color bad = MyAppColors.lightRed;

    return Container(
      decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/images/card_bg.png'),
          fit: BoxFit.fill,
        ),
        color: Colors.white,
        border: Border.all(color: MyAppColors.lightGrey),
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppStyles.body(
                    fontWeight: FontWeight.w600,
                    color: Colors.black.withValues(alpha: 0.75),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: (isPositive ? ok : bad),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  percent != null
                      ? '${percent!}% ${isPositive ? 'Positive' : 'Negative'}'
                      : 'Insufficient Data',
                  style: AppStyles.body3(color: MyAppColors.themeText),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.0),
          Row(
            children: [
              MyShowImage(
                height: 100,
                width: 90,
                shape: BoxShape.rectangle,
                imagePath: imageLocalPath,
                imageUrl: imageUrl,
                imageAsset: MyAssets.interestProfileRectangle,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        Flexible(
                          child: flagCard(
                            count: greenCount,
                            isPositive: true,
                            isNeutral: false,
                          ),
                        ),
                        SpaceW10(),
                        Flexible(
                          child: flagCard(
                            count: redCount,
                            isPositive: false,
                            isNeutral: false,
                          ),
                        ),
                      ],
                    ),
                    SpaceH4(),
                    flagCard(
                      count: neutralCount,
                      isPositive: false,
                      isNeutral: true,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

CardWidget flagCard({
  required int count,
  required isPositive,
  required isNeutral,
}) {
  return CardWidget(
    width: double.maxFinite,
    padding: 12,
    radius: 10,
    color: isPositive
        ? MyAppColors.lightGreen.withValues(alpha: 0.50)
        : isNeutral
        ? MyAppColors.lightGrey2.withValues(alpha: 0.50)
        : MyAppColors.lightRed.withValues(alpha: 0.50),
    showShadow: false,
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Image.asset(
              MyAssets.flag,
              color: isPositive
                  ? MyAppColors.green
                  : isNeutral
                  ? MyAppColors.blue
                  : MyAppColors.red,
            ),
            SpaceW4(),
            Text(
              isPositive
                  ? 'Green'
                  : isNeutral
                  ? 'Neutral'
                  : 'Red',
              style: AppStyles.body2(),
            ),
          ],
        ),
        Text(count.toString(), style: AppStyles.body2()),
      ],
    ),
  );
}
