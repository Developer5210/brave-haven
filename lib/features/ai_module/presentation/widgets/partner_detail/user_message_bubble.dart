import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../app/themes/app_colors.dart';
import '../../../../../app/themes/app_spacings.dart';
import '../../../../../app/themes/app_text_styles.dart';
import '../../../../../core/utils/time_formatter.dart';
import '../../../../../shared/widgets/ai_module/app_audio_player.dart';
import '../../../domain/entities/ai_message_entity.dart';
import '../../bloc/ai_chat_cubit.dart';
import '../../bloc/ai_chat_state.dart';

class UserMessageBubble extends StatelessWidget {
  final AiMessageEntity message;
  final VoidCallback onRetry;
  final VoidCallback onDelete;

  const UserMessageBubble({
    Key? key,
    required this.message,
    required this.onRetry,
    required this.onDelete,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: GestureDetector(
        onLongPress: () => _showOptions(context),
        child: Container(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.75,
          ),
          padding: const EdgeInsets.all(AppSpacings.lg),
          decoration: BoxDecoration(
            color: message.status == MessageStatus.failed
                ? AppColors.errorLight
                : AppColors.messageBubbleUser,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(4),
              bottomLeft: Radius.circular(20),
              bottomRight: Radius.circular(20),
            ),
            border: message.status == MessageStatus.failed
                ? Border.all(color: AppColors.errorBorder, width: 1.5)
                : null,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // Voice player or text content
              if (message.isVoiceMessage && message.voicePath != null)
                BlocBuilder<AiChatCubit, AiChatState>(
                  builder: (context, state) {
                    if (state is! AiChatLoaded) {
                      return const SizedBox.shrink();
                    }

                    final audioPath = message.voicePath!;
                    final isPlaying = state.playingAudioPath == audioPath;
                    final currentPosition =
                        state.audioPositions[audioPath] ?? 0;
                    final totalDuration = state.audioDurations[audioPath] ?? 0;

                    return AppAudioPlayer(
                      isPlaying: isPlaying,
                      isDownloading: false,
                      isLocallyAvailable: true,
                      downloadProgress: 0.0,
                      currentPosition: currentPosition,
                      totalDuration: totalDuration,
                      onPlayPause: () {
                        context.read<AiChatCubit>().playAudio(audioPath);
                      },
                      onSeek: (dx, seekContext) {
                        context.read<AiChatCubit>().seekAudio(
                          audioPath,
                          dx,
                          seekContext,
                        );
                      },
                    );
                  },
                ),

              if (!message.isVoiceMessage)
                Text(
                  message.textContent,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: message.status == MessageStatus.failed
                        ? AppColors.error
                        : AppColors.textPrimary,
                  ),
                ),

              const SizedBox(height: AppSpacings.sm),

              // Status and timestamp
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildStatusIcon(),
                  const SizedBox(width: AppSpacings.xs),
                  Text(
                    TimeFormatter.formatMessageTime(message.timestamp),
                    style: AppTextStyles.timestamp.copyWith(
                      color: message.status == MessageStatus.failed
                          ? AppColors.error
                          : AppColors.textTertiary,
                    ),
                  ),
                ],
              ),

              // Retry button for failed messages
              if (message.status == MessageStatus.failed) ...[
                const SizedBox(height: AppSpacings.sm),
                InkWell(
                  onTap: onRetry,
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacings.sm,
                      vertical: AppSpacings.xs,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.refresh_rounded,
                          size: AppSpacings.iconSmall,
                          color: AppColors.error,
                        ),
                        const SizedBox(width: AppSpacings.xs),
                        Text(
                          'Retry',
                          style: AppTextStyles.buttonSmall.copyWith(
                            color: AppColors.error,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusIcon() {
    switch (message.status) {
      case MessageStatus.sending:
        return SizedBox(
          width: 14,
          height: 14,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: AppColors.primary,
          ),
        );
      case MessageStatus.sent:
        return Icon(Icons.done_all_rounded, size: 16, color: AppColors.success);
      case MessageStatus.failed:
        return Icon(Icons.error_rounded, size: 16, color: AppColors.error);
    }
  }

  void _showOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Container(
              margin: const EdgeInsets.symmetric(vertical: AppSpacings.md),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.borderLight,
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            if (message.status == MessageStatus.failed)
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.infoLight,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.refresh_rounded,
                    color: AppColors.info,
                    size: AppSpacings.iconMedium,
                  ),
                ),
                title: Text('Retry', style: AppTextStyles.bodyMedium),
                onTap: () {
                  Navigator.pop(context);
                  onRetry();
                },
              ),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.errorLight,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.delete_outline_rounded,
                  color: AppColors.error,
                  size: AppSpacings.iconMedium,
                ),
              ),
              title: Text('Delete', style: AppTextStyles.bodyMedium),
              onTap: () {
                Navigator.pop(context);
                onDelete();
              },
            ),
            const SizedBox(height: AppSpacings.sm),
          ],
        ),
      ),
    );
  }
}
