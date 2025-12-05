// lib/features/ai_module/presentation/screens/partner_detail/ai_chat_tab.dart
// OPTIMIZED VERSION

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../app/themes/app_colors.dart';
import '../../../../../app/themes/app_text_styles.dart';
import '../../../../../shared/widgets/app_empty_state.dart';
import '../../../../../shared/widgets/app_error_state.dart';
import '../../../../../shared/widgets/app_loading.dart';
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
      listener: _handleStateChanges,
      builder: (context, state) {
        if (state is AiChatLoading) {
          return const AppLoadingState(message: 'Loading your journal...');
        }

        if (state is AiChatError) {
          return AppErrorState(
            message: state.message,
            onRetry: () => context.read<AiChatCubit>().loadMessages(
              widget.interestProfileId,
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

              // Input bar or voice recorder
              if (!_isRecording)
                ChatInputBar(
                  controller: _textController,
                  onSend: _handleSendText,
                  onVoicePressed: () => setState(() => _isRecording = true),
                  isLoading: state.isSendingMessage,
                )
              else
                VoiceRecorderWidget(
                  onRecordingComplete: (audioPath, waveForms) {
                    _handleSendVoice(audioPath, waveForms);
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

  void _handleStateChanges(BuildContext context, AiChatState state) {
    // Show error snackbar
    if (state is AiChatLoaded && state.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            state.errorMessage!,
            style: AppTextStyles.bodySmall.copyWith(color: Colors.white),
          ),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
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
            style: AppTextStyles.bodySmall.copyWith(color: Colors.white),
          ),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    }
  }

  Widget _buildEmptyState() {
    return AppEmptyState(
      icon: Icons.chat_bubble_outline,
      title: 'Start Your Journey',
      message:
          'Share your thoughts and feelings about ${widget.profileName}. '
          'I\'m here to listen and help you understand your emotions.',
      infoBox: AppInfoBox(
        icon: Icons.mic,
        title: 'How to begin',
        message: 'Type a message or tap the mic to speak',
        backgroundColor: AppColors.infoLight,
        iconColor: AppColors.info,
      ),
    );
  }

  void _handleSendText(String text) {
    context.read<AiChatCubit>().sendTextMessage(
      text: text,
      interestProfileId: widget.interestProfileId,
      profileName: widget.profileName,
      redFlags: widget.redFlags,
      greenFlags: widget.greenFlags,
    );
    _textController.clear();

    // Auto-scroll to bottom
    _autoScroll();
  }

  void _handleSendVoice(String audioPath, List<double>? waveForms) {
    context.read<AiChatCubit>().sendVoiceMessage(
      audioPath: audioPath,
      interestProfileId: widget.interestProfileId,
      profileName: widget.profileName,
      redFlags: widget.redFlags,
      greenFlags: widget.greenFlags,
      waveForms: waveForms,
    );

    // Auto-scroll to bottom
    _autoScroll();
  }

  void _autoScroll() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients && mounted) {
        _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _showDeleteDialog(String messageId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Delete Message', style: AppTextStyles.h4),
        content: Text(
          'Are you sure you want to delete this message? This action cannot be undone.',
          style: AppTextStyles.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'CANCEL',
              style: AppTextStyles.button.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<AiChatCubit>().deleteMessage(messageId);
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: Text(
              'DELETE',
              style: AppTextStyles.button.copyWith(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }
}
