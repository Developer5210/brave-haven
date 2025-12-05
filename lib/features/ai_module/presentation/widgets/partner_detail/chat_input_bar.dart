import 'package:app/shared/widgets/app_buttons.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../../../app/themes/app_colors.dart' show AppColors;
import '../../../../../app/themes/app_decorations.dart';
import '../../../../../app/themes/app_spacings.dart';
import '../../../../../app/themes/app_text_styles.dart';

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
        horizontal: AppSpacings.lg,
        vertical: AppSpacings.md,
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
            AppButtons.icon(
              icon: CupertinoIcons.mic,
              isLoading: isLoading,
              onPressed: onVoicePressed,
              backgroundColor: AppColors.purpleIconBgLight,
              iconColor: AppColors.primary,
            ),

            // Container(
            //   margin: const EdgeInsets.only(bottom: 4),
            //   decoration: BoxDecoration(
            //     color: AppColors.primaryLight.withValues(alpha: 0.15),
            //     shape: BoxShape.circle,
            //   ),
            //   child: IconButton(
            //     onPressed: isLoading ? null : ,
            //     icon: const Icon(Icons.mic),
            //     color: AppColors.primary,
            //     iconSize: AppSpacings.iconLarge,
            //     tooltip: 'Voice message',
            //   ),
            // ),
            const SizedBox(width: AppSpacings.md),

            // Text field
            Expanded(
              child: TextField(
                controller: controller,
                enabled: !isLoading,
                maxLines: null,
                textCapitalization: TextCapitalization.sentences,
                style: AppTextStyles.bodyMedium,
                decoration: AppDecorations.inputDecoration(
                  hintText: 'Write your message',
                  fillColor: AppColors.overlay,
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

            const SizedBox(width: AppSpacings.md),

            // Send button
            AppButtons.icon(
              icon: CupertinoIcons.paperplane,
              isLoading: isLoading,
              onPressed: () {
                final text = controller.text.trim();
                if (text.isNotEmpty) {
                  onSend(text);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
