import 'package:app/app/themes/app_styles.dart';
import 'package:app/app/themes/colors.dart';
import 'package:app/core/constants/assets.dart';
import 'package:app/shared/widgets/show_image.dart';
import 'package:app/shared/widgets/spaces.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:just_audio/just_audio.dart' as ja;

import '../../data/models/jnl_model.dart';
import '../../domain/entities/jnl_entity.dart';
import '../bloc/journal_chat_cubit.dart';
import 'voice_player_widget.dart';

class UserMessageBubble extends StatelessWidget {
  final MyAiMessageEntity message;
  final VoidCallback onDelete;
  final VoidCallback onRetry;
  final bool isRetrying; // Keep for backward compatibility but won't use
  final Function(
    String?, {
    required String? messageId,
    required String? voiceUrl,
  })
  onPlayAudio;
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

  const UserMessageBubble({
    super.key,
    required this.message,
    required this.onDelete,
    required this.onRetry,
    required this.isRetrying,
    required this.onPlayAudio,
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
    final isText = message.request.text != null;
    final hasVoice =
        message.request.voicePath != null || message.request.voiceUrl != null;

    return Align(
      alignment: Alignment.centerRight,
      child: Padding(
        padding: const EdgeInsets.only(right: 16, bottom: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            _buildHeader(),
            const SpaceH10(),
            _buildMessageContent(context, isText, hasVoice),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text('You', style: AppStyles.body()),
            Text(
              _formatDateTime(message.lastModifiedAt),
              style: AppStyles.body4(),
            ),
          ],
        ),
        const SizedBox(width: 4),
        MyShowImage(imageAsset: MyAssets.userAiAvatar),
      ],
    );
  }

  Widget _buildMessageContent(
    BuildContext context,
    bool isText,
    bool hasVoice,
  ) {
    return Padding(
      padding: const EdgeInsets.only(right: 20.0),
      child: InkWell(
        onLongPress: onDelete,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: MyAppColors.lightPrimary3,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(12),
              bottomLeft: Radius.circular(12),
              bottomRight: Radius.circular(12),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isText)
                Text(
                  message.request.text!,
                  style: AppStyles.body2().copyWith(
                    color: Colors.black87,
                    height: 1.4,
                  ),
                ),
              if (hasVoice) ...[
                if (isText) const SizedBox(height: 8),
                VoicePlayerWidget(
                  voicePath: message.request.voicePath,
                  voiceUrl: message.request.voiceUrl,
                  messageId: message.messageId,
                  isUserMessage: true,
                  onPlay: onPlayAudio,
                  audioPlayer: audioPlayer,
                  currentlyPlayingPath: currentlyPlayingPath,
                  getAudioState: getAudioState,
                  effectivePath: effectivePath,
                  audioKeyFor: audioKeyFor,
                  seekAudio: seekAudio,
                  downloadingKey: downloadingKey,
                ),
              ],
              const SizedBox(height: 6),
              _buildStatusIndicator(),
              const SizedBox(height: 4),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusIndicator() {
    // ✅ FIX: Use message.status directly, not isRetrying parameter
    final bool showLoading = message.status == MessageStatus.sending;
    final bool showFailed = message.status == MessageStatus.failed;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Show loader if sending
        if (showLoading)
          const SizedBox(
            width: 14,
            height: 14,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation(Colors.white70),
            ),
          )
        else
          _StatusIcon(status: message.status),

        // Show retry button only if failed
        if (showFailed)
          InkWell(
            onTap: onRetry,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
              child: const Icon(Icons.refresh, size: 16, color: Colors.orange),
            ),
          ),
      ],
    );
  }

  String _formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final messageDate = DateTime(dateTime.year, dateTime.month, dateTime.day);
    final timeStr = DateFormat('h:mm a').format(dateTime);

    if (messageDate == today) return 'Today at $timeStr';
    if (messageDate == yesterday) return 'Yesterday at $timeStr';

    final daysDifference = today.difference(messageDate).inDays;
    if (daysDifference < 7) {
      return '${DateFormat('EEEE').format(dateTime)} at $timeStr';
    }

    if (dateTime.year == now.year) {
      return '${DateFormat('MMM d').format(dateTime)} at $timeStr';
    }

    return '${DateFormat('d MMM yyyy').format(dateTime)} at $timeStr';
  }
}

class _StatusIcon extends StatelessWidget {
  final MessageStatus status;

  const _StatusIcon({required this.status});

  @override
  Widget build(BuildContext context) {
    switch (status) {
      case MessageStatus.sending:
        return const SizedBox(
          width: 14,
          height: 14,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation(Colors.white70),
          ),
        );
      case MessageStatus.sent:
        return const Icon(Icons.done_all, size: 14, color: MyAppColors.grey);
      case MessageStatus.failed:
        return const SizedBox.shrink();
    }
  }
}
