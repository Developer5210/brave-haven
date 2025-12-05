// lib/features/wake_words/presentation/widgets/date_icon.dart

import 'package:flutter/material.dart';

import '../../../../app/themes/text_styles.dart';
import '../../../../app/themes/colors.dart';
import '../../../../core/utils/date_format_util.dart';
import '../../../../shared/widgets/spaces.dart';

class DateIcon extends StatelessWidget {
  final bool isDate;
  final bool isString;
  final dynamic date;

  const DateIcon({
    super.key,
    required this.isDate,
    required this.date,
    required this.isString,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          isDate ? Icons.calendar_month_outlined : Icons.schedule_outlined,
          color: MyAppColors.grey,
          size: 17,
        ),
        SpaceW2(),
        Text(
          isDate
              ? (isString
                    ? FormateDate.formatDateString(date)
                    : FormateDate.formatDate(date))
              : (isString
                    ? FormateDate.formatTimeString(date)
                    : FormateDate.formatTime(date)),
          style: AppStyles.body3(),
        ),
      ],
    );
  }
}
