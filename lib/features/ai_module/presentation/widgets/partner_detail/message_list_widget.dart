// lib/features/ai_module/presentation/widgets/message_list_widget.dart

import 'package:flutter/material.dart';

import '../../../domain/entities/ai_message_entity.dart';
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
    // Reverse the messages list so newest messages appear at bottom
    final reversedMessages = messages.reversed.toList();

    return ListView.builder(
      controller: scrollController,
      reverse: true,
      // This makes the list start from bottom
      padding: const EdgeInsets.all(16),
      itemCount: reversedMessages.length,
      itemBuilder: (context, index) {
        final message = reversedMessages[index];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Spacing at the top (which appears at bottom due to reverse)
            if (index == 0) const SizedBox(height: 24),

            // User's message shown first
            UserMessageBubble(
              message: message,
              onRetry: () => onRetry(message),
              onDelete: () => onDelete(message.messageId),
            ),

            const SizedBox(height: 12),

            // AI's response (if available) - shown after user message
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
