// lib/features/ai_module/presentation/widgets/voice_player_widget.dart

import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

class VoicePlayerWidget extends StatefulWidget {
  final String audioPath;
  final List<double>? waveForms;

  const VoicePlayerWidget({Key? key, required this.audioPath, this.waveForms})
    : super(key: key);

  @override
  State<VoicePlayerWidget> createState() => _VoicePlayerWidgetState();
}

class _VoicePlayerWidgetState extends State<VoicePlayerWidget> {
  final AudioPlayer _player = AudioPlayer();
  bool _isPlaying = false;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;

  @override
  void initState() {
    super.initState();
    _initPlayer();
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _initPlayer() async {
    try {
      await _player.setFilePath(widget.audioPath);

      _player.durationStream.listen((duration) {
        setState(() => _duration = duration ?? Duration.zero);
      });

      _player.positionStream.listen((position) {
        setState(() => _position = position);
      });

      _player.playerStateStream.listen((state) {
        setState(() => _isPlaying = state.playing);

        if (state.processingState == ProcessingState.completed) {
          _player.seek(Duration.zero);
          setState(() => _isPlaying = false);
        }
      });
    } catch (e) {
      print('Error loading audio: $e');
    }
  }

  void _togglePlayPause() {
    if (_isPlaying) {
      _player.pause();
    } else {
      _player.play();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          // Play/Pause button
          IconButton(
            onPressed: _togglePlayPause,
            icon: Icon(_isPlaying ? Icons.pause : Icons.play_arrow),
            color: Colors.purple,
          ),

          // Waveform or progress bar
          Expanded(
            child: Column(
              children: [
                if (widget.waveForms != null)
                  _buildWaveform()
                else
                  LinearProgressIndicator(
                    value: _duration.inMilliseconds > 0
                        ? _position.inMilliseconds / _duration.inMilliseconds
                        : 0,
                    backgroundColor: Colors.grey[300],
                    valueColor: const AlwaysStoppedAnimation(Colors.purple),
                  ),
                const SizedBox(height: 4),
                Text(
                  '${_formatDuration(_position)} / ${_formatDuration(_duration)}',
                  style: const TextStyle(fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWaveform() {
    return SizedBox(
      height: 40,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: widget.waveForms!.map((amplitude) {
          return Container(
            width: 2,
            height: 40 * amplitude,
            decoration: BoxDecoration(
              color: Colors.purple,
              borderRadius: BorderRadius.circular(1),
            ),
          );
        }).toList(),
      ),
    );
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes.toString().padLeft(2, '0');
    final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}
