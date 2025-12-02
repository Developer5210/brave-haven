// lib/features/safety_module/presentation/widgets/active_recording_card.dart

import 'package:flutter/material.dart';

import '../../../../app/themes/app_styles.dart';
import '../../../../app/themes/colors.dart';
import '../../../../shared/widgets/button.dart';
import '../../../../shared/widgets/card_widget.dart';
import '../../../wake_words/domain/entities/recording_status_entity.dart';

class ActiveRecordingCard extends StatelessWidget {
  final RecordingStatusEntity recordingStatus;
  final String elapsedTime;
  final VoidCallback onSave;

  const ActiveRecordingCard({
    super.key,
    required this.recordingStatus,
    required this.elapsedTime,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    return CardWidget(
      padding: 16,
      color: Colors.red.shade50,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with recording indicator
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.red.withValues(alpha: 0.5),
                      blurRadius: 10,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.fiber_manual_record,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Recording in Progress',
                      style: AppStyles.body(
                        fontWeight: FontWeight.w600,
                        color: Colors.red.shade900,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Evidence is being captured',
                      style: AppStyles.body4(color: Colors.red.shade700),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),
          const Divider(height: 1, color: Colors.red),
          const SizedBox(height: 16),

          // Elapsed Time - Large Display
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.red.shade200, width: 2),
              ),
              child: Column(
                children: [
                  Text(
                    'ELAPSED TIME',
                    style: AppStyles.body4(
                      color: Colors.red.shade700,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    elapsedTime,
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: Colors.red.shade900,
                      letterSpacing: 2,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Recording Details
          _InfoRow(
            icon: Icons.mic_outlined,
            label: 'Wake Word',
            value: recordingStatus.wakeWord.isNotEmpty
                ? recordingStatus.wakeWord
                : 'Evidence',
          ),

          const SizedBox(height: 10),

          _InfoRow(
            icon: Icons.category_outlined,
            label: 'Category',
            value: recordingStatus.category.toUpperCase(),
          ),

          if (recordingStatus.filePath.isNotEmpty) ...[
            const SizedBox(height: 10),
            _InfoRow(
              icon: Icons.folder_outlined,
              label: 'File',
              value: recordingStatus.filePath.split('/').last,
              valueOverflow: true,
            ),
          ],

          const SizedBox(height: 16),

          // Save Button
          MyButtons.basic(
            height: 50,
            onPressed: onSave,
            title: 'Stop & Save Recording',
            color: Colors.green,
          ),

          const SizedBox(height: 12),

          // Info message
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.orange.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.orange.shade200),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline, size: 16, color: Colors.orange),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Recording continues until you save it',
                    style: AppStyles.body4(color: Colors.orange.shade900),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool valueOverflow;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueOverflow = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: MyAppColors.grey),
        const SizedBox(width: 8),
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: AppStyles.body4(color: MyAppColors.grey)),
              if (valueOverflow)
                Flexible(
                  child: Text(
                    value,
                    style: AppStyles.body4(
                      color: MyAppColors.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.right,
                    overflow: TextOverflow.ellipsis,
                  ),
                )
              else
                Text(
                  value,
                  style: AppStyles.body4(
                    color: MyAppColors.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.right,
                ),
            ],
          ),
        ),
      ],
    );
  }
}
