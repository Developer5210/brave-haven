import 'package:flutter/material.dart';

import '../../../../../app/themes/ai_module_colors.dart';
import '../../../../../app/themes/ai_module_spacings.dart';
import '../../../../../app/themes/ai_module_text_styles.dart';
import '../../../../../core/utils/time_formatter.dart';
import '../../../domain/entities/ai_message_entity.dart';
import 'voice_player_widget.dart';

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
          padding: const EdgeInsets.all(AiModuleSpacings.lg),
          decoration: BoxDecoration(
            color: message.status == MessageStatus.failed
                ? AiModuleColors.errorLight
                : AiModuleColors.userMessageBg,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(4),
              bottomLeft: Radius.circular(20),
              bottomRight: Radius.circular(20),
            ),
            border: message.status == MessageStatus.failed
                ? Border.all(color: AiModuleColors.errorBorder, width: 1.5)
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
                VoicePlayerWidget(audioPath: message.voicePath!),

              if (!message.isVoiceMessage)
                Text(
                  message.textContent,
                  style: AiModuleTextStyles.bodyMedium.copyWith(
                    color: message.status == MessageStatus.failed
                        ? AiModuleColors.error
                        : AiModuleColors.textPrimary,
                  ),
                ),

              const SizedBox(height: AiModuleSpacings.sm),

              // Status and timestamp
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildStatusIcon(),
                  const SizedBox(width: AiModuleSpacings.xs),
                  Text(
                    TimeFormatter.formatMessageTime(message.timestamp),
                    style: AiModuleTextStyles.timestamp.copyWith(
                      color: message.status == MessageStatus.failed
                          ? AiModuleColors.error
                          : AiModuleColors.textTertiary,
                    ),
                  ),
                ],
              ),

              // Retry button for failed messages
              if (message.status == MessageStatus.failed) ...[
                const SizedBox(height: AiModuleSpacings.sm),
                InkWell(
                  onTap: onRetry,
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AiModuleSpacings.sm,
                      vertical: AiModuleSpacings.xs,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.refresh_rounded,
                          size: AiModuleSpacings.iconSmall,
                          color: AiModuleColors.error,
                        ),
                        const SizedBox(width: AiModuleSpacings.xs),
                        Text(
                          'Retry',
                          style: AiModuleTextStyles.buttonSmall.copyWith(
                            color: AiModuleColors.error,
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
            color: AiModuleColors.primary,
          ),
        );
      case MessageStatus.sent:
        return Icon(
          Icons.done_all_rounded,
          size: 16,
          color: AiModuleColors.success,
        );
      case MessageStatus.failed:
        return Icon(Icons.error_rounded, size: 16, color: AiModuleColors.error);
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
              margin: const EdgeInsets.symmetric(vertical: AiModuleSpacings.md),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AiModuleColors.borderLight,
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            if (message.status == MessageStatus.failed)
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AiModuleColors.infoLight,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.refresh_rounded,
                    color: AiModuleColors.info,
                    size: AiModuleSpacings.iconMedium,
                  ),
                ),
                title: Text('Retry', style: AiModuleTextStyles.bodyMedium),
                onTap: () {
                  Navigator.pop(context);
                  onRetry();
                },
              ),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AiModuleColors.errorLight,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.delete_outline_rounded,
                  color: AiModuleColors.error,
                  size: AiModuleSpacings.iconMedium,
                ),
              ),
              title: Text('Delete', style: AiModuleTextStyles.bodyMedium),
              onTap: () {
                Navigator.pop(context);
                onDelete();
              },
            ),
            const SizedBox(height: AiModuleSpacings.sm),
          ],
        ),
      ),
    );
  }
}
