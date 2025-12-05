import 'package:flutter/material.dart';

import '../../../../../app/themes/app_spacings.dart';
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
      padding: const EdgeInsets.all(AppSpacings.lg),
      itemCount: reversedMessages.length,
      // Performance optimizations
      cacheExtent: 1000,
      // Cache more items for smoother scrolling
      addAutomaticKeepAlives: true,
      // Keep alive for better performance
      addRepaintBoundaries: true,
      // Isolate repaints
      itemBuilder: (context, index) {
        final message = reversedMessages[index];

        return _MessageItem(
          key: ValueKey(message.messageId),
          message: message,
          isFirst: index == 0,
          onRetry: () => onRetry(message),
          onDelete: () => onDelete(message.messageId),
        );
      },
    );
  }
}

// Separate widget for each message item for better performance
class _MessageItem extends StatefulWidget {
  final AiMessageEntity message;
  final bool isFirst;
  final VoidCallback onRetry;
  final VoidCallback onDelete;

  const _MessageItem({
    Key? key,
    required this.message,
    required this.isFirst,
    required this.onRetry,
    required this.onDelete,
  }) : super(key: key);

  @override
  State<_MessageItem> createState() => _MessageItemState();
}

class _MessageItemState extends State<_MessageItem>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Add spacing at the top of the first message
        if (widget.isFirst) const SizedBox(height: AppSpacings.xxl),

        // User's message bubble
        UserMessageBubble(
          message: widget.message,
          onRetry: widget.onRetry,
          onDelete: widget.onDelete,
        ),

        const SizedBox(height: AppSpacings.md),

        // AI's response card (if available and sent successfully)
        if (widget.message.hasAnalysis &&
            widget.message.status == MessageStatus.sent)
          AiResponseCard(
            analysis: widget.message.aiResponse!,
            concernLevel: widget.message.aiResponse!.concernLevel,
          ),

        const SizedBox(height: AppSpacings.xxl),
      ],
    );
  }
}
