// lib/features/wake_words/presentation/widgets/trusted_contacts_info.dart

import 'package:flutter/material.dart';

import '../../../../app/themes/app_styles.dart';
import '../../../../app/themes/colors.dart';
import '../../../../core/constants/assets.dart';
import '../../../../shared/widgets/card_widget.dart';

class TrustedContactsInfo extends StatelessWidget {
  final int count;
  final VoidCallback onTapRefresh;

  const TrustedContactsInfo({
    super.key,
    required this.count,
    required this.onTapRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final ok = count > 0;
    return CardWidget(
      padding: 10,
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 8.0),
            child: Image.asset(
              ok ? MyAssets.shield : MyAssets.info,
              color: ok ? MyAppColors.green : MyAppColors.yellow,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              ok
                  ? 'Trusted contacts: $count'
                  : 'No trusted contacts. Add at least one to start.',
              style: AppStyles.body(),
            ),
          ),
          IconButton(
            tooltip: 'Refresh',
            onPressed: onTapRefresh,
            icon: Image.asset(MyAssets.retry),
          ),
        ],
      ),
    );
  }
}
