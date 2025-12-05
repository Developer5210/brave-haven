// lib/features/wake_words/presentation/widgets/review_card.dart

import 'package:flutter/material.dart';

import '../../../../app/themes/text_styles.dart';
import '../../../../shared/widgets/card_widget.dart';

class ReviewCard extends StatelessWidget {
  final String text;

  const ReviewCard({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return CardWidget(
      padding: 10,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Recognized Text', style: AppStyles.body()),
          const SizedBox(height: 6),
          Text(text, style: AppStyles.body2()),
        ],
      ),
    );
  }
}
