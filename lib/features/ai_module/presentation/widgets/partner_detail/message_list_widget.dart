import 'package:flutter/material.dart';

import '../../../../../app/themes/ai_module_spacings.dart';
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
    final reversedMessages = messages.reversed.toList();

    return ListView.builder(
      controller: scrollController,
      reverse: true,
      padding: const EdgeInsets.all(AiModuleSpacings.lg),
      itemCount: reversedMessages.length,
      itemBuilder: (context, index) {
        final message = reversedMessages[index];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (index == 0) const SizedBox(height: AiModuleSpacings.xxl),

            // User's message
            UserMessageBubble(
              message: message,
              onRetry: () => onRetry(message),
              onDelete: () => onDelete(message.messageId),
            ),

            const SizedBox(height: AiModuleSpacings.md),

            // AI's response
            if (message.hasAnalysis && message.status == MessageStatus.sent)
              AiResponseCard(
                analysis: message.aiResponse!,
                concernLevel: message.aiResponse!.concernLevel,
              ),

            const SizedBox(height: AiModuleSpacings.xxl),
          ],
        );
      },
    );
  }
}
