import 'dart:async';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:uuid/uuid.dart';

import '../../../../../app/themes/ai_module_colors.dart';
import '../../../../../app/themes/ai_module_spacings.dart';
import '../../../../../app/themes/ai_module_text_styles.dart';

class VoiceRecorderWidget extends StatefulWidget {
  final Function(String audioPath, List<double> waveForms) onRecordingComplete;
  final VoidCallback onCancel;

  const VoiceRecorderWidget({
    Key? key,
    required this.onRecordingComplete,
    required this.onCancel,
  }) : super(key: key);

  @override
  State<VoiceRecorderWidget> createState() => _VoiceRecorderWidgetState();
}

class _VoiceRecorderWidgetState extends State<VoiceRecorderWidget>
    with SingleTickerProviderStateMixin {
  final AudioRecorder _recorder = AudioRecorder();
  bool _isRecording = false;
  Duration _duration = Duration.zero;
  Timer? _timer;
  String? _audioPath;
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat();
    _startRecording();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _animationController.dispose();
    _recorder.dispose();
    super.dispose();
  }

  Future<void> _startRecording() async {
    try {
      if (await _recorder.hasPermission()) {
        final dir = await getTemporaryDirectory();
        final fileName = 'voice_${const Uuid().v4()}.wav';
        _audioPath = '${dir.path}/$fileName';

        const config = RecordConfig(
          encoder: AudioEncoder.wav,
          sampleRate: 16000,
          numChannels: 1,
          bitRate: 256000,
        );

        await _recorder.start(config, path: _audioPath!);

        setState(() => _isRecording = true);

        _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
          setState(() {
            _duration = Duration(seconds: timer.tick);
          });
        });
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Microphone permission denied',
                style: AiModuleTextStyles.bodySmall.copyWith(
                  color: Colors.white,
                ),
              ),
              backgroundColor: AiModuleColors.error,
            ),
          );
        }
        widget.onCancel();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Recording failed: $e',
              style: AiModuleTextStyles.bodySmall.copyWith(color: Colors.white),
            ),
            backgroundColor: AiModuleColors.error,
          ),
        );
      }
      widget.onCancel();
    }
  }

  Future<void> _stopRecording() async {
    _timer?.cancel();
    await _recorder.stop();

    if (_audioPath != null) {
      final waveForms = List<double>.generate(50, (i) => 0.5);
      widget.onRecordingComplete(_audioPath!, waveForms);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AiModuleSpacings.lg,
        vertical: AiModuleSpacings.lg,
      ),
      decoration: BoxDecoration(
        color: AiModuleColors.recordingBg,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            // Cancel button
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: IconButton(
                onPressed: () async {
                  await _recorder.cancel();
                  widget.onCancel();
                },
                icon: const Icon(Icons.close_rounded),
                color: AiModuleColors.error,
                iconSize: AiModuleSpacings.iconLarge,
              ),
            ),

            const SizedBox(width: AiModuleSpacings.lg),

            // Recording animation
            AnimatedBuilder(
              animation: _animationController,
              builder: (context, child) {
                return Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: AiModuleColors.recordingDot,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AiModuleColors.recordingDot.withOpacity(
                          0.5 + (_animationController.value * 0.5),
                        ),
                        blurRadius: 8 + (_animationController.value * 4),
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                );
              },
            ),

            const SizedBox(width: AiModuleSpacings.md),

            // Duration
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Recording...',
                    style: AiModuleTextStyles.caption.copyWith(
                      color: AiModuleColors.error,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _formatDuration(_duration),
                    style: AiModuleTextStyles.h3.copyWith(
                      color: AiModuleColors.error,
                    ),
                  ),
                ],
              ),
            ),

            // Stop/Send button
            Container(
              decoration: BoxDecoration(
                gradient: AiModuleColors.primaryGradient,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AiModuleColors.primary.withOpacity(0.4),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: IconButton(
                onPressed: _stopRecording,
                icon: const Icon(Icons.send_rounded),
                color: Colors.white,
                iconSize: AiModuleSpacings.iconLarge,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes.toString().padLeft(2, '0');
    final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}
