import 'package:app/app/themes/app_styles.dart';
import 'package:app/app/themes/colors.dart';
import 'package:app/shared/widgets/gradient_icon.dart';
import 'package:flutter/material.dart';
import 'package:record/record.dart';

class InputBar extends StatelessWidget {
  final TextEditingController controller;
  final bool isRecording;
  final Duration recordingElapsed;
  final AudioRecorder recorder;
  final VoidCallback onSendText;
  final VoidCallback onStartRecording;
  final VoidCallback onCancelRecording;
  final VoidCallback onFinishRecording;
  final VoidCallback onTextChanged;

  const InputBar({
    super.key,
    required this.controller,
    required this.isRecording,
    required this.recordingElapsed,
    required this.recorder,
    required this.onSendText,
    required this.onStartRecording,
    required this.onCancelRecording,
    required this.onFinishRecording,
    required this.onTextChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 10,
          ),
        ],
      ),
      child: isRecording ? _buildRecordingBar() : _buildTypingBar(),
    );
  }

  Widget _buildTypingBar() {
    final canSend = controller.text.trim().isNotEmpty;

    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: controller,
            minLines: 1,
            maxLines: 3,
            onChanged: (_) => onTextChanged(),
            decoration: InputDecoration(
              hintText: 'Write your message...',
              hintStyle: AppStyles.body2(color: MyAppColors.textGrey),
              filled: true,
              fillColor: MyAppColors.field,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 12,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        canSend
            ? GradientIconButton(
                radius: 45,
                icon: Icons.send_outlined,
                onTap: onSendText,
              )
            : GradientIconButton(
                radius: 45,
                icon: Icons.mic_outlined,
                onTap: onStartRecording,
              ),
      ],
    );
  }

  Widget _buildRecordingBar() {
    return Row(
      children: [
        Text(
          _formatDuration(recordingElapsed),
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            color: Colors.red,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFF3F4F6),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFFE5E7EB)),
            ),
            child: _RecordingWaveAnimation(),
          ),
        ),
        const SizedBox(width: 12),
        IconButton(
          tooltip: 'Delete',
          onPressed: onCancelRecording,
          icon: const Icon(Icons.delete, color: Colors.redAccent),
        ),
        FloatingActionButton(
          onPressed: onFinishRecording,
          mini: true,
          backgroundColor: MyAppColors.primary,
          elevation: 2,
          child: const Icon(Icons.send, color: Colors.white, size: 20),
        ),
      ],
    );
  }

  String _formatDuration(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    return '${twoDigits(d.inMinutes.remainder(60))}:'
        '${twoDigits(d.inSeconds.remainder(60))}';
  }
}

class _RecordingWaveAnimation extends StatefulWidget {
  const _RecordingWaveAnimation();

  @override
  State<_RecordingWaveAnimation> createState() =>
      _RecordingWaveAnimationState();
}

class _RecordingWaveAnimationState extends State<_RecordingWaveAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: List.generate(30, (index) {
            final height =
                4.0 +
                (20 *
                    (0.5 +
                        0.5 *
                            (index % 3 == 0
                                ? _controller.value
                                : 1 - _controller.value)));
            return Container(
              width: 2,
              height: height,
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(1),
              ),
            );
          }),
        );
      },
    );
  }
}
