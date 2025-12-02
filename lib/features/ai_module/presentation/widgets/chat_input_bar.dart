// lib/features/ai_module/presentation/widgets/chat_input_bar.dart

import 'package:flutter/material.dart';

class ChatInputBar extends StatelessWidget {
  final TextEditingController controller;
  final Function(String) onSend;
  final VoidCallback onVoicePressed;
  final bool isLoading;

  const ChatInputBar({
    Key? key,
    required this.controller,
    required this.onSend,
    required this.onVoicePressed,
    this.isLoading = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            // Voice button
            IconButton(
              onPressed: isLoading ? null : onVoicePressed,
              icon: const Icon(Icons.mic),
              color: Colors.purple,
              tooltip: 'Voice message',
            ),

            const SizedBox(width: 8),

            // Text field
            Expanded(
              child: TextField(
                controller: controller,
                enabled: !isLoading,
                maxLines: null,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: 'Share your thoughts...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide(color: Colors.grey[300]!),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide(color: Colors.grey[300]!),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: const BorderSide(color: Colors.purple),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  filled: true,
                  fillColor: Colors.grey[50],
                ),
                onSubmitted: isLoading
                    ? null
                    : (text) {
                        if (text.trim().isNotEmpty) {
                          onSend(text);
                        }
                      },
              ),
            ),

            const SizedBox(width: 8),

            // Send button
            IconButton(
              onPressed: isLoading
                  ? null
                  : () {
                      final text = controller.text.trim();
                      if (text.isNotEmpty) {
                        onSend(text);
                      }
                    },
              icon: isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.send),
              color: Colors.purple,
              tooltip: 'Send message',
            ),
          ],
        ),
      ),
    );
  }
}
