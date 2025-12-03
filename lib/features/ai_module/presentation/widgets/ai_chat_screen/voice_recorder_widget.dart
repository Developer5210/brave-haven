// lib/features/ai_module/presentation/widgets/voice_recorder_widget.dart

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:uuid/uuid.dart';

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

class _VoiceRecorderWidgetState extends State<VoiceRecorderWidget> {
  final AudioRecorder _recorder = AudioRecorder();
  bool _isRecording = false;
  Duration _duration = Duration.zero;
  Timer? _timer;
  String? _audioPath;

  @override
  void initState() {
    super.initState();
    _startRecording();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _recorder.dispose();
    super.dispose();
  }

  Future<void> _startRecording() async {
    try {
      if (await _recorder.hasPermission()) {
        // Get temp directory
        final dir = await getTemporaryDirectory();
        final fileName = 'voice_${const Uuid().v4()}.wav'; // ✅ Changed to .wav
        _audioPath = '${dir.path}/$fileName';

        // ✅ Configure for WAV format with Vosk-compatible settings
        const config = RecordConfig(
          encoder: AudioEncoder.wav, // WAV format
          sampleRate: 16000, // 16kHz (Vosk requirement)
          numChannels: 1, // Mono (Vosk requirement)
          bitRate: 256000, // Good quality
        );

        await _recorder.start(config, path: _audioPath!);

        setState(() => _isRecording = true);

        // Start timer
        _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
          setState(() {
            _duration = Duration(seconds: timer.tick);
          });
        });
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Microphone permission denied')),
          );
        }
        widget.onCancel();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Recording failed: $e')));
      }
      widget.onCancel();
    }
  }

  Future<void> _stopRecording() async {
    _timer?.cancel();
    await _recorder.stop();

    if (_audioPath != null) {
      // TODO: Generate waveforms (simplified for now)
      final waveForms = List<double>.generate(50, (i) => 0.5);

      widget.onRecordingComplete(_audioPath!, waveForms);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.red[50],
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            // Cancel button
            IconButton(
              onPressed: () async {
                await _recorder.cancel();
                widget.onCancel();
              },
              icon: const Icon(Icons.close),
              color: Colors.red,
            ),

            const SizedBox(width: 16),

            // Recording animation
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
              ),
            ),

            const SizedBox(width: 12),

            // Duration
            Expanded(
              child: Text(
                _formatDuration(_duration),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            // Stop/Send button
            IconButton(
              onPressed: _stopRecording,
              icon: const Icon(Icons.send),
              color: Colors.purple,
              iconSize: 28,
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
