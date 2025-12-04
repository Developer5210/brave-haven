import 'package:flutter/material.dart';

import '../../../../../app/themes/ai_module_colors.dart';
import '../../../../../app/themes/ai_module_text_styles.dart';

class AnalyticsPatternsCard extends StatelessWidget {
  final List<String> patterns;

  const AnalyticsPatternsCard({Key? key, required this.patterns})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AiModuleColors.patternsCardBg,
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
                  color: AiModuleColors.patternsIconBg,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.sync_rounded, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Patterns I Notice',
                  style: AiModuleTextStyles.h3.copyWith(
                    color: AiModuleColors.cardText,
                    fontWeight: FontWeight.normal,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Pattern list with bullet points
          ...patterns.asMap().entries.map((entry) {
            final index = entry.key;
            final pattern = entry.value;

            return Padding(
              padding: EdgeInsets.only(
                bottom: index < patterns.length - 1 ? 12 : 0,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: AiModuleColors.patternsPoints,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      pattern,
                      style: AiModuleTextStyles.bodyMedium.copyWith(
                        color: AiModuleColors.cardText,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }
}
