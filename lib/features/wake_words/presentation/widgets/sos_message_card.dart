// lib/features/wake_words/presentation/widgets/sos_message_card.dart

import 'package:flutter/material.dart';

import '../../../../app/themes/app_styles.dart';
import '../../../../shared/widgets/button.dart';
import '../../../../shared/widgets/card_widget.dart';

class SosMessageCard extends StatelessWidget {
  final String message;
  final VoidCallback? onEdit;
  final bool enabled;

  const SosMessageCard({
    super.key,
    required this.message,
    required this.onEdit,
    required this.enabled,
  });

  @override
  Widget build(BuildContext context) {
    return CardWidget(
      padding: 10,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text('SOS Message', style: AppStyles.body())),
              if (!enabled)
                const Icon(Icons.lock, size: 16, color: Colors.black45),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Profile details and location will be added automatically',
            style: AppStyles.body3(),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF8F9FA),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              message.isEmpty ? 'No message set (tap Edit to add)' : message,
              style: AppStyles.body3(
                color: message.isEmpty ? Colors.grey : Colors.black87,
              ),
            ),
          ),
          const SizedBox(height: 12),
          MyButtons.outline(
            height: 50,
            title: 'Edit Message',
            onPressed: onEdit ?? () {},
          ),
        ],
      ),
    );
  }
}
