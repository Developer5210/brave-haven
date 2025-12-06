// lib/shared/widgets/media/app_audio_player.dart
// DEBUG VERSION - Add this temporarily to see what values are being passed

import 'package:flutter/material.dart';

import '../../../app/themes/app_colors.dart';
import '../../../app/themes/app_spacings.dart';
import '../../../app/themes/app_text_styles.dart';

class AppAudioPlayer extends StatelessWidget {
  final bool isPlaying;
  final bool isDownloading;
  final bool isLocallyAvailable;
  final double downloadProgress;
  final int currentPosition;
  final int totalDuration;
  final VoidCallback onPlayPause;
  final Function(double, BuildContext) onSeek;

  const AppAudioPlayer({
    Key? key,
    required this.isPlaying,
    required this.isDownloading,
    required this.isLocallyAvailable,
    required this.downloadProgress,
    required this.currentPosition,
    required this.totalDuration,
    required this.onPlayPause,
    required this.onSeek,
  }) : super(key: key);

  String _formatDuration(int milliseconds) {
    if (milliseconds <= 0) return '0:00';
    final seconds = milliseconds ~/ 1000;
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes.toString().padLeft(1, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    // DEBUG: Print values - Show EVERY update
    print('🎵 AUDIO PLAYER DEBUG:');
    print('   isPlaying: $isPlaying');
    print(
      '   currentPosition: $currentPosition ms (${_formatDuration(currentPosition)})',
    );
    print(
      '   totalDuration: $totalDuration ms (${_formatDuration(totalDuration)})',
    );
    print(
      '   progress: ${totalDuration > 0 ? (currentPosition / totalDuration * 100).toStringAsFixed(1) : 0}%',
    );
    print('   ---');

    return Row(
      children: [
        _buildPlayButton(),
        const SizedBox(width: AppSpacings.md),
        Expanded(child: _buildSeekBar(context)),
        const SizedBox(width: AppSpacings.md),
        _buildDuration(),
      ],
    );
  }

  Widget _buildPlayButton() {
    if (isDownloading) {
      return Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 48,
            height: 48,
            child: CircularProgressIndicator(
              value: downloadProgress.clamp(0.0, 1.0),
              strokeWidth: 3,
              color: AppColors.primary,
            ),
          ),
          Text(
            '${(downloadProgress * 100).toInt()}%',
            style: AppTextStyles.caption.copyWith(fontSize: 9),
          ),
        ],
      );
    }

    return Container(
      width: 48,
      height: 48,
      decoration: const BoxDecoration(
        color: AppColors.primary,
        shape: BoxShape.circle,
      ),
      child: IconButton(
        padding: EdgeInsets.zero,
        icon: Icon(
          !isLocallyAvailable
              ? Icons.cloud_download_outlined
              : (isPlaying ? Icons.pause : Icons.play_arrow),
          color: Colors.white,
          size: 24,
        ),
        onPressed: onPlayPause,
      ),
    );
  }

  Widget _buildSeekBar(BuildContext context) {
    return SizedBox(
      height: 24,
      child: LayoutBuilder(
        builder: (seekContext, constraints) {
          const radius = 6.0;
          final trackW = constraints.maxWidth - (radius * 2);

          // Ensure valid values - use max of 1 if duration is 0
          final max = totalDuration > 0 ? totalDuration.toDouble() : 1.0;
          final cur = currentPosition.toDouble().clamp(0.0, max);
          final prog = (cur / max).clamp(0.0, 1.0);
          final thumbX = radius + (trackW * prog);

          return GestureDetector(
            onTapDown: isLocallyAvailable && totalDuration > 0
                ? (details) => onSeek(details.localPosition.dx, seekContext)
                : null,
            onHorizontalDragUpdate: isLocallyAvailable && totalDuration > 0
                ? (details) => onSeek(details.localPosition.dx, seekContext)
                : null,
            child: Stack(
              alignment: Alignment.centerLeft,
              children: [
                // Background track
                Positioned(
                  left: radius,
                  right: radius,
                  child: Container(
                    height: 6,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
                // Progress track
                Positioned(
                  left: radius,
                  child: Container(
                    width: (trackW * prog).clamp(0.0, trackW),
                    height: 6,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
                // Thumb
                if (totalDuration > 0)
                  Positioned(
                    left: (thumbX - radius).clamp(
                      0.0,
                      constraints.maxWidth - (radius * 2),
                    ),
                    child: Container(
                      width: radius * 2,
                      height: radius * 2,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.15),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildDuration() {
    final displayTime = totalDuration > 0
        ? _formatDuration(totalDuration)
        : _formatDuration(currentPosition);

    return SizedBox(
      width: 40,
      child: Text(
        displayTime,
        style: AppTextStyles.caption.copyWith(
          color: AppColors.textSecondary,
          fontWeight: FontWeight.w500,
        ),
        textAlign: TextAlign.end,
      ),
    );
  }
}
