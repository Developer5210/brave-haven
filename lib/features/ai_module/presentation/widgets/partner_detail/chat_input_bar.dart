import 'package:flutter/material.dart';

import '../../../../../app/themes/ai_module_colors.dart';
import '../../../../../app/themes/ai_module_decorations.dart';
import '../../../../../app/themes/ai_module_spacings.dart';
import '../../../../../app/themes/ai_module_text_styles.dart';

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
      padding: const EdgeInsets.symmetric(
        horizontal: AiModuleSpacings.lg,
        vertical: AiModuleSpacings.md,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            offset: const Offset(0, -4),
            blurRadius: 12,
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            // Voice button
            Container(
              margin: const EdgeInsets.only(bottom: 4),
              decoration: BoxDecoration(
                color: AiModuleColors.primaryLight.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: IconButton(
                onPressed: isLoading ? null : onVoicePressed,
                icon: const Icon(Icons.mic),
                color: AiModuleColors.primary,
                iconSize: AiModuleSpacings.iconLarge,
                tooltip: 'Voice message',
              ),
            ),

            const SizedBox(width: AiModuleSpacings.md),

            // Text field
            Expanded(
              child: TextField(
                controller: controller,
                enabled: !isLoading,
                maxLines: null,
                textCapitalization: TextCapitalization.sentences,
                style: AiModuleTextStyles.bodyMedium,
                decoration: AiModuleDecorations.inputDecoration(
                  hintText: 'Write your message',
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

            const SizedBox(width: AiModuleSpacings.md),

            // Send button
            Container(
              margin: const EdgeInsets.only(bottom: 4),
              decoration: BoxDecoration(
                gradient: isLoading ? null : AiModuleColors.primaryGradient,
                color: isLoading ? AiModuleColors.borderLight : null,
                shape: BoxShape.circle,
                boxShadow: isLoading
                    ? null
                    : [
                        BoxShadow(
                          color: AiModuleColors.primary.withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
              ),
              child: IconButton(
                onPressed: isLoading
                    ? null
                    : () {
                        final text = controller.text.trim();
                        if (text.isNotEmpty) {
                          onSend(text);
                        }
                      },
                icon: isLoading
                    ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AiModuleColors.textTertiary,
                        ),
                      )
                    : const Icon(Icons.send_rounded),
                color: Colors.white,
                iconSize: AiModuleSpacings.iconMedium,
                tooltip: 'Send message',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
