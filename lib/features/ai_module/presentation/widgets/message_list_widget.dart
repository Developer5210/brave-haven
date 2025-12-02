// lib/features/ai_module/presentation/widgets/message_list_widget.dart

import 'package:flutter/material.dart';

import '../../domain/entities/ai_message_entity.dart';
import 'ai_response_card.dart';
import 'user_message_bubble.dart';

class MessageListWidget extends StatelessWidget {
  final List<AiMessageEntity> messages;
  final ScrollController scrollController;
  final Function(AiMessageEntity) onRetry;
  final Function(String) onDelete;

  const MessageListWidget({
    Key? key,
    required this.messages,
    required this.scrollController,
    required this.onRetry,
    required this.onDelete,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      controller: scrollController,
      padding: const EdgeInsets.all(16),
      itemCount: messages.length,
      itemBuilder: (context, index) {
        final message = messages[index];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // User's message
            UserMessageBubble(
              message: message,
              onRetry: () => onRetry(message),
              onDelete: () => onDelete(message.messageId),
            ),

            const SizedBox(height: 12),

            // AI's response (if available)
            if (message.hasAnalysis && message.status == MessageStatus.sent)
              AiResponseCard(
                analysis: message.aiResponse!,
                concernLevel: message.aiResponse!.concernLevel,
              ),

            const SizedBox(height: 24),
          ],
        );
      },
    );
  }
}
