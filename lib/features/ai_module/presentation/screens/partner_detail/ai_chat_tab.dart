import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../app/themes/ai_module_colors.dart';
import '../../../../../app/themes/ai_module_spacings.dart';
import '../../../../../app/themes/ai_module_text_styles.dart';
import '../../bloc/ai_chat_cubit.dart';
import '../../bloc/ai_chat_state.dart';
import '../../widgets/partner_detail/chat_input_bar.dart';
import '../../widgets/partner_detail/message_list_widget.dart';
import '../../widgets/partner_detail/voice_recorder_widget.dart';

class AiJournalTab extends StatefulWidget {
  final String interestProfileId;
  final String profileName;
  final List<String> redFlags;
  final List<String> greenFlags;

  const AiJournalTab({
    Key? key,
    required this.interestProfileId,
    required this.profileName,
    required this.redFlags,
    required this.greenFlags,
  }) : super(key: key);

  @override
  State<AiJournalTab> createState() => _AiJournalTabState();
}

class _AiJournalTabState extends State<AiJournalTab>
    with AutomaticKeepAliveClientMixin {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isRecording = false;

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return BlocConsumer<AiChatCubit, AiChatState>(
      listener: (context, state) {
        if (state is AiChatLoaded && state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                state.errorMessage!,
                style: AiModuleTextStyles.bodySmall.copyWith(
                  color: Colors.white,
                ),
              ),
              backgroundColor: AiModuleColors.error,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              action: SnackBarAction(
                label: 'DISMISS',
                textColor: Colors.white,
                onPressed: () => context.read<AiChatCubit>().clearError(),
              ),
            ),
          );
        }
        if (state is AiChatError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                state.message,
                style: AiModuleTextStyles.bodySmall.copyWith(
                  color: Colors.white,
                ),
              ),
              backgroundColor: AiModuleColors.error,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          );
        }
      },
      builder: (context, state) {
        if (state is AiChatLoading) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(color: AiModuleColors.primary),
                const SizedBox(height: AiModuleSpacings.lg),
                Text(
                  'Loading your journal...',
                  style: AiModuleTextStyles.bodyMedium.copyWith(
                    color: AiModuleColors.textSecondary,
                  ),
                ),
              ],
            ),
          );
        }

        if (state is AiChatError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(AiModuleSpacings.xxxl),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(AiModuleSpacings.xl),
                    decoration: BoxDecoration(
                      color: AiModuleColors.errorLight,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.error_outline,
                      size: 48,
                      color: AiModuleColors.error,
                    ),
                  ),
                  const SizedBox(height: AiModuleSpacings.xl),
                  Text(
                    'Oops! Something went wrong',
                    style: AiModuleTextStyles.h3,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AiModuleSpacings.sm),
                  Text(
                    state.message,
                    style: AiModuleTextStyles.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AiModuleSpacings.xxl),
                  ElevatedButton.icon(
                    onPressed: () => context.read<AiChatCubit>().loadMessages(
                      widget.interestProfileId,
                    ),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Retry'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AiModuleColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AiModuleSpacings.xl,
                        vertical: AiModuleSpacings.md,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        if (state is AiChatLoaded) {
          return Column(
            children: [
              Expanded(
                child: state.messages.isEmpty
                    ? _buildEmptyState()
                    : MessageListWidget(
                        messages: state.messages,
                        scrollController: _scrollController,
                        onRetry: (message) {
                          context.read<AiChatCubit>().retryMessage(
                            failedMessage: message,
                            profileName: widget.profileName,
                            redFlags: widget.redFlags,
                            greenFlags: widget.greenFlags,
                          );
                        },
                        onDelete: (messageId) => _showDeleteDialog(messageId),
                      ),
              ),
              if (!_isRecording)
                ChatInputBar(
                  controller: _textController,
                  onSend: (text) {
                    context.read<AiChatCubit>().sendTextMessage(
                      text: text,
                      interestProfileId: widget.interestProfileId,
                      profileName: widget.profileName,
                      redFlags: widget.redFlags,
                      greenFlags: widget.greenFlags,
                    );
                    _textController.clear();
                  },
                  onVoicePressed: () => setState(() => _isRecording = true),
                  isLoading: state.isSendingMessage,
                ),
              if (_isRecording)
                VoiceRecorderWidget(
                  onRecordingComplete: (audioPath, waveForms) {
                    context.read<AiChatCubit>().sendVoiceMessage(
                      audioPath: audioPath,
                      interestProfileId: widget.interestProfileId,
                      profileName: widget.profileName,
                      redFlags: widget.redFlags,
                      greenFlags: widget.greenFlags,
                      waveForms: waveForms,
                    );
                    setState(() => _isRecording = false);
                  },
                  onCancel: () => setState(() => _isRecording = false),
                ),
            ],
          );
        }

        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AiModuleSpacings.xxxl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(AiModuleSpacings.xxl),
              decoration: BoxDecoration(
                color: AiModuleColors.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.chat_bubble_outline,
                size: 64,
                color: AiModuleColors.primary,
              ),
            ),
            const SizedBox(height: AiModuleSpacings.xxl),
            Text(
              'Start Your Journey',
              style: AiModuleTextStyles.h2.copyWith(
                color: AiModuleColors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AiModuleSpacings.md),
            Text(
              'Share your thoughts and feelings about ${widget.profileName}. '
              'I\'m here to listen and help you understand your emotions.',
              textAlign: TextAlign.center,
              style: AiModuleTextStyles.bodyMedium.copyWith(
                color: AiModuleColors.textSecondary,
              ),
            ),
            const SizedBox(height: AiModuleSpacings.xxxl),
            Container(
              padding: const EdgeInsets.all(AiModuleSpacings.lg),
              decoration: BoxDecoration(
                color: AiModuleColors.infoLight,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.mic,
                    size: AiModuleSpacings.iconMedium,
                    color: AiModuleColors.info,
                  ),
                  const SizedBox(width: AiModuleSpacings.sm),
                  Flexible(
                    child: Text(
                      'Type a message or tap the mic to speak',
                      style: AiModuleTextStyles.bodySmall.copyWith(
                        color: AiModuleColors.info,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteDialog(String messageId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Delete Message', style: AiModuleTextStyles.h4),
        content: Text(
          'Are you sure you want to delete this message? This action cannot be undone.',
          style: AiModuleTextStyles.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'CANCEL',
              style: AiModuleTextStyles.button.copyWith(
                color: AiModuleColors.textSecondary,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<AiChatCubit>().deleteMessage(messageId);
            },
            style: TextButton.styleFrom(foregroundColor: AiModuleColors.error),
            child: Text(
              'DELETE',
              style: AiModuleTextStyles.button.copyWith(
                color: AiModuleColors.error,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
