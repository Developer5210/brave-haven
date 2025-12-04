import 'package:flutter/material.dart';

import '../../../../../app/themes/ai_module_colors.dart';
import '../../../../../app/themes/ai_module_text_styles.dart';

class AnalyticsReflectionCard extends StatelessWidget {
  final String reflection;

  const AnalyticsReflectionCard({Key? key, required this.reflection})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AiModuleColors.reflectionCardBg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AiModuleColors.reflectionIconBg,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.auto_awesome_outlined,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'A Gentle Thought',
                  style: AiModuleTextStyles.h3.copyWith(
                    color: AiModuleColors.cardText,
                    fontWeight: FontWeight.normal,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Reflection text
          Text(
            reflection,
            style: AiModuleTextStyles.bodyMedium.copyWith(
              fontStyle: FontStyle.italic,
              color: AiModuleColors.cardText,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}
