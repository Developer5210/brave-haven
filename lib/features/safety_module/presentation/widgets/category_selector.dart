// lib/features/wake_words/presentation/widgets/category_selector.dart

import 'package:app/app/themes/app_colors.dart';
import 'package:flutter/material.dart';

import '../../../../app/themes/text_styles.dart';
import '../../../../shared/widgets/card_widget.dart';

class CategorySelector extends StatelessWidget {
  final String value;
  final ValueChanged<String?>? onChanged;

  const CategorySelector({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return CardWidget(
      padding: 10,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Select Category', style: AppStyles.body2()),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              SizedBox(
                width: 130,
                child: RadioListTile<String>(
                  activeColor: AppColors.primary,
                  contentPadding: EdgeInsets.zero,
                  value: 'sos',
                  groupValue: value,
                  onChanged: onChanged,
                  title: Text('SOS', style: AppStyles.body2()),
                  dense: true,
                ),
              ),
              SizedBox(
                width: 130,
                child: RadioListTile<String>(
                  activeColor: AppColors.primary,
                  contentPadding: EdgeInsets.zero,
                  value: 'evidence',
                  groupValue: value,
                  onChanged: onChanged,
                  title: Text('Evidence', style: AppStyles.body2()),
                  dense: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
