// lib/shared/widgets/media/app_audio_player.dart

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
    final seconds = milliseconds ~/ 1000;
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes.toString().padLeft(1, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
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
              value: downloadProgress,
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
          final max = totalDuration;
          final cur = currentPosition;
          final prog = max > 0 ? (cur / max).clamp(0.0, 1.0) : 0.0;
          final thumbX = radius + (trackW * prog);

          return GestureDetector(
            onTapDown: isLocallyAvailable
                ? (details) => onSeek(details.localPosition.dx, seekContext)
                : null,
            onHorizontalDragUpdate: isLocallyAvailable
                ? (details) => onSeek(details.localPosition.dx, seekContext)
                : null,
            child: Stack(
              alignment: Alignment.centerLeft,
              children: [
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
                Positioned(
                  left: radius,
                  child: Container(
                    width: trackW * prog,
                    height: 6,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
                if (max > 0)
                  Positioned(
                    left: thumbX - radius,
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
    return Text(
      totalDuration > 0
          ? _formatDuration(totalDuration)
          : _formatDuration(currentPosition),
      style: AppTextStyles.caption.copyWith(
        color: AppColors.textSecondary,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}
