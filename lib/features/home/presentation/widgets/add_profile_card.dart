import 'package:flutter/material.dart';

import '../../../../app/themes/text_styles.dart';
import '../../../../core/constants/strings.dart';
import '../../../../shared/widgets/card_widget.dart';
import '../../../../shared/widgets/spaces.dart';

class AddProfileCard extends StatelessWidget {
  final Function()? onTap;

  const AddProfileCard({super.key, this.onTap});

  @override
  Widget build(BuildContext context) {
    return CardWidget(
      height: 175,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SpaceH10(),
          Text(Strings.noProfileTitle, style: AppStyles.body()),
          SpaceH2(),
          Text(
            Strings.noProfileTag,
            style: AppStyles.body3(),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
