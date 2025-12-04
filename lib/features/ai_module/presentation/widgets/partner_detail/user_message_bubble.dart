// lib/features/ai_module/presentation/widgets/user_message_bubble.dart

import 'package:flutter/material.dart';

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
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: message.status == MessageStatus.failed
                ? Colors.red[100]
                : Colors.blue[100],
            borderRadius: BorderRadius.circular(16),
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
                  style: const TextStyle(fontSize: 16, color: Colors.black87),
                ),

              const SizedBox(height: 8),

              // Status and timestamp
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildStatusIcon(),
                  const SizedBox(width: 8),
                  Text(
                    TimeFormatter.formatMessageTime(message.timestamp),
                    style: TextStyle(fontSize: 11, color: Colors.grey[700]),
                  ),
                ],
              ),

              // Retry button for failed messages
              if (message.status == MessageStatus.failed) ...[
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh, size: 16),
                  label: const Text('Retry'),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.red[900],
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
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
        return const SizedBox(
          width: 14,
          height: 14,
          child: CircularProgressIndicator(strokeWidth: 2),
        );
      case MessageStatus.sent:
        return const Icon(Icons.done_all, size: 16, color: Colors.green);
      case MessageStatus.failed:
        return const Icon(Icons.error, size: 16, color: Colors.red);
    }
  }

  void _showOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (message.status == MessageStatus.failed)
              ListTile(
                leading: const Icon(Icons.refresh, color: Colors.blue),
                title: const Text('Retry'),
                onTap: () {
                  Navigator.pop(context);
                  onRetry();
                },
              ),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text('Delete'),
              onTap: () {
                Navigator.pop(context);
                onDelete();
              },
            ),
          ],
        ),
      ),
    );
  }
}
