// lib/features/ai_module/presentation/widgets/ai_response_card.dart

import 'package:flutter/material.dart';

import '../../../domain/entities/gpt_analysis_entity.dart';

class AiResponseCard extends StatelessWidget {
  final GptAnalysisEntity analysis;
  final ConcernLevel concernLevel;

  const AiResponseCard({
    Key? key,
    required this.analysis,
    required this.concernLevel,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _getConcernColor().withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with AI icon
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.purple[100],
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.psychology,
                  size: 20,
                  color: Colors.purple,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Brave Haven AI',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.purple,
                  ),
                ),
              ),
              _buildConcernBadge(),
            ],
          ),

          const SizedBox(height: 16),

          // Immediate response
          if (analysis.immediateResponse.isNotEmpty) ...[
            Text(
              analysis.immediateResponse,
              style: const TextStyle(
                fontSize: 15,
                height: 1.5,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 12),
          ],

          // Emotional insight
          if (analysis.emotionalInsight.isNotEmpty) ...[
            _buildSection(
              iconColor: Colors.pink,
              title: 'What I\'m Sensing',
              content: analysis.emotionalInsight,
            ),
            const SizedBox(height: 12),
          ],

          // Pattern observation
          if (analysis.patternObservation.isNotEmpty) ...[
            _buildSection(
              icon: Icons.sync,
              iconColor: Colors.orange,
              title: 'Pattern I Notice',
              content: analysis.patternObservation,
            ),
            const SizedBox(height: 12),
          ],

          // Flags
          if (analysis.flagsDetected.red.isNotEmpty ||
              analysis.flagsDetected.green.isNotEmpty) ...[
            _buildFlagsSection(),
            const SizedBox(height: 12),
          ],

          // Gentle guidance
          if (analysis.gentleGuidance.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue[200]!),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.lightbulb_outline,
                    size: 20,
                    color: Colors.blue[700],
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      analysis.gentleGuidance,
                      style: TextStyle(
                        fontSize: 14,
                        fontStyle: FontStyle.italic,
                        color: Colors.blue[900],
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSection({
    IconData? icon,
    required Color iconColor,
    required String title,
    required String content,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (icon != null) ...[
              Icon(icon, size: 16, color: iconColor),
              const SizedBox(width: 6),
            ],
            Text(
              title,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: iconColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          content,
          style: const TextStyle(
            fontSize: 14,
            height: 1.4,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }

  Widget _buildFlagsSection() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (analysis.flagsDetected.red.isNotEmpty) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.flag, size: 16, color: Colors.red),
                const SizedBox(width: 6),
                Expanded(
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: analysis.flagsDetected.red
                        .map((flag) => _buildFlagChip(flag, Colors.red))
                        .toList(),
                  ),
                ),
              ],
            ),
            if (analysis.flagsDetected.green.isNotEmpty)
              const SizedBox(height: 8),
          ],

          if (analysis.flagsDetected.green.isNotEmpty)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.verified, size: 16, color: Colors.green),
                const SizedBox(width: 6),
                Expanded(
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: analysis.flagsDetected.green
                        .map((flag) => _buildFlagChip(flag, Colors.green))
                        .toList(),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildFlagChip(String flag, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        flag,
        style: TextStyle(
          fontSize: 12,
          color: color,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildConcernBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _getConcernColor().withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_getConcernIcon(), size: 14, color: _getConcernColor()),
          const SizedBox(width: 4),
          Text(
            concernLevel.toDisplayString(),
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: _getConcernColor(),
            ),
          ),
        ],
      ),
    );
  }

  Color _getConcernColor() {
    switch (concernLevel) {
      case ConcernLevel.low:
        return Colors.green;
      case ConcernLevel.medium:
        return Colors.orange;
      case ConcernLevel.high:
        return Colors.red;
    }
  }

  IconData _getConcernIcon() {
    switch (concernLevel) {
      case ConcernLevel.low:
        return Icons.check_circle;
      case ConcernLevel.medium:
        return Icons.warning;
      case ConcernLevel.high:
        return Icons.error;
    }
  }
}
