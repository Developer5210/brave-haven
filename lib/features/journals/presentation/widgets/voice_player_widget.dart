import 'package:app/app/themes/colors.dart';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart' as ja;

import '../bloc/journal_chat_cubit.dart';

class VoicePlayerWidget extends StatelessWidget {
  final String? voicePath;
  final String? voiceUrl;
  final String? messageId;
  final bool isUserMessage;
  final Function(
    String?, {
    required String? messageId,
    required String? voiceUrl,
  })
  onPlay;
  final ja.AudioPlayer audioPlayer;
  final String? currentlyPlayingPath;
  final AudioPlaybackState Function(String) getAudioState;
  final String? Function(String?, String?) effectivePath;
  final String Function({
    String? messageId,
    String? localPath,
    String? voiceUrl,
  })
  audioKeyFor;
  final Function(String, double, BuildContext) seekAudio;
  final String? downloadingKey;

  const VoicePlayerWidget({
    super.key,
    required this.voicePath,
    required this.voiceUrl,
    required this.messageId,
    required this.isUserMessage,
    required this.onPlay,
    required this.audioPlayer,
    required this.currentlyPlayingPath,
    required this.getAudioState,
    required this.effectivePath,
    required this.audioKeyFor,
    required this.seekAudio,
    required this.downloadingKey,
  });

  @override
  Widget build(BuildContext context) {
    final effectPath = effectivePath(voicePath, messageId);
    final isActive = effectPath != null && currentlyPlayingPath == effectPath;
    final stateKey = audioKeyFor(
      messageId: messageId,
      localPath: effectPath,
      voiceUrl: voiceUrl,
    );
    final audioState = getAudioState(stateKey);

    final isDownloading =
        downloadingKey != null &&
        (messageId == downloadingKey || voiceUrl == downloadingKey);

    return Row(
      children: [
        _buildPlayButton(isDownloading, isActive),
        const SizedBox(width: 8),
        Expanded(
          child: _buildProgressBar(
            context,
            effectPath,
            isActive,
            audioState,
            isDownloading,
          ),
        ),
      ],
    );
  }

  Widget _buildPlayButton(bool isDownloading, bool isActive) {
    return GestureDetector(
      onTap: isDownloading
          ? null
          : () => onPlay(voicePath, messageId: messageId, voiceUrl: voiceUrl),
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: isUserMessage ? Colors.white : MyAppColors.primary,
          shape: BoxShape.circle,
        ),
        child: isDownloading
            ? const Padding(
                padding: EdgeInsets.all(8.0),
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Icon(
                isActive && audioPlayer.playing
                    ? Icons.pause
                    : Icons.play_arrow,
                size: 20,
                color: isUserMessage ? MyAppColors.primary : Colors.white,
              ),
      ),
    );
  }

  Widget _buildProgressBar(
    BuildContext context,
    String? effectPath,
    bool isActive,
    AudioPlaybackState audioState,
    bool isDownloading,
  ) {
    return StreamBuilder<int>(
      stream: isActive
          ? audioPlayer.positionStream.map((d) => d.inMilliseconds)
          : null,
      builder: (_, snap) {
        final current = isActive
            ? (snap.data ?? audioState.lastPosition)
            : audioState.lastPosition;
        final max = audioState.maxDuration;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTapDown: (d) => effectPath == null
                  ? null
                  : seekAudio(effectPath, d.localPosition.dx, context),
              onHorizontalDragUpdate: (d) => effectPath == null
                  ? null
                  : seekAudio(effectPath, d.localPosition.dx, context),
              child: _buildProgressTrack(context, current, max),
            ),
            const SizedBox(height: 4),
            _buildTimeLabel(current, max, effectPath, isDownloading),
          ],
        );
      },
    );
  }

  Widget _buildProgressTrack(BuildContext context, int current, int max) {
    return SizedBox(
      height: 20,
      child: LayoutBuilder(
        builder: (_, constraints) {
          final track = constraints.maxWidth - 12;
          final prog = max > 0 ? (current / max).clamp(0.0, 1.0) : 0.0;
          final thumbX = 6 + (track * prog);

          return Stack(
            alignment: Alignment.centerLeft,
            children: [
              Positioned(
                left: 6,
                right: 6,
                child: Container(
                  height: 4,
                  color: isUserMessage
                      ? Colors.black.withValues(alpha: .35)
                      : Colors.black12,
                ),
              ),
              Positioned(
                left: 6,
                child: Container(
                  width: track * prog,
                  height: 4,
                  color: isUserMessage ? Colors.black54 : MyAppColors.primary,
                ),
              ),
              if (max > 0)
                Positioned(
                  left: thumbX - 6,
                  child: Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: isUserMessage
                          ? Colors.black54
                          : MyAppColors.primary,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: .2),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTimeLabel(
    int current,
    int max,
    String? effectPath,
    bool isDownloading,
  ) {
    String text;
    if (max > 0) {
      text =
          '${_formatDuration(Duration(milliseconds: current))} / '
          '${_formatDuration(Duration(milliseconds: max))}';
    } else if (isDownloading) {
      text = 'Downloading...';
    } else if (effectPath == null) {
      text = 'Tap to download & play';
    } else {
      text = _formatDuration(Duration(milliseconds: current));
    }

    return Text(
      text,
      style: const TextStyle(color: Colors.black54, fontSize: 11),
    );
  }

  String _formatDuration(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    return '${twoDigits(d.inMinutes.remainder(60))}:'
        '${twoDigits(d.inSeconds.remainder(60))}';
  }
}
