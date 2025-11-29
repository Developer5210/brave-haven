// lib/features/wake_words/presentation/widgets/active_recording_banner.dart

import 'package:flutter/material.dart';

import '../../../../app/themes/app_styles.dart';
import '../../../../app/themes/colors.dart';
import '../../../../shared/widgets/card_widget.dart';
import '../../domain/entities/recording_status_entity.dart';

class ActiveRecordingBanner extends StatelessWidget {
  final RecordingStatusEntity recordingStatus;
  final VoidCallback onSave;

  const ActiveRecordingBanner({
    super.key,
    required this.recordingStatus,
    required this.onSave,
  });

  String _formatDuration(int milliseconds) {
    final seconds = milliseconds ~/ 1000;
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    final secs = seconds % 60;

    if (hours > 0) {
      return '${hours.toString().padLeft(1, '0')}:${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(1, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  Widget _infoRow(String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 18, color: MyAppColors.primary),
        const SizedBox(width: 8),
        Text('$label: ', style: AppStyles.body()),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(color: Colors.black54),
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final active = recordingStatus.active;

    return CardWidget(
      margin: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: active ? Colors.red.shade50 : Colors.grey.shade100,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  active
                      ? Icons.fiber_manual_record
                      : Icons.stop_circle_outlined,
                  color: active ? Colors.red : MyAppColors.themeBlack,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      active
                          ? 'Recording in Background'
                          : 'No Active Recording',
                      style: AppStyles.body(),
                    ),
                    if (!active)
                      Text(
                        'Evidence wake word will trigger recording',
                        style: AppStyles.body3(),
                      ),
                  ],
                ),
              ),
            ],
          ),
          if (active) ...[
            const SizedBox(height: 16),
            const Divider(height: 1, color: MyAppColors.lightGrey),
            const SizedBox(height: 16),
            _infoRow(
              'Elapsed',
              _formatDuration(recordingStatus.elapsedMs),
              Icons.timer_outlined,
            ),
            const SizedBox(height: 10),
            _infoRow(
              'Wake Word',
              recordingStatus.wakeWord.isNotEmpty
                  ? recordingStatus.wakeWord
                  : 'evidence',
              Icons.mic_outlined,
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: onSave,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.save),
                label: const Text(
                  'Stop & Save Recording',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
