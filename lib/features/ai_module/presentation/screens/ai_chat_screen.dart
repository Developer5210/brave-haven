// lib/features/ai_module/presentation/screens/ai_chat_screen.dart

import 'package:app/app/routes/route_names.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../bloc/ai_chat_cubit.dart';
import '../bloc/ai_chat_state.dart';
import '../widgets/chat_input_bar.dart';
import '../widgets/message_list_widget.dart';
import '../widgets/voice_recorder_widget.dart';

class AiChatScreen extends StatefulWidget {
  final String interestProfileId;
  final String profileName;
  final List<String> redFlags; // NEW
  final List<String> greenFlags; // NEW

  const AiChatScreen({
    Key? key,
    required this.interestProfileId,
    required this.profileName,
    required this.redFlags,
    required this.greenFlags,
  }) : super(key: key);

  @override
  State<AiChatScreen> createState() => _AiChatScreenState();
}

class _AiChatScreenState extends State<AiChatScreen> {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isRecording = false;

  @override
  void initState() {
    super.initState();
    // Load messages when screen opens
    context.read<AiChatCubit>().loadMessages(widget.interestProfileId);
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      Future.delayed(const Duration(milliseconds: 300), () {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.profileName),
            const Text(
              'AI Journal',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w300),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.analytics_outlined),
            onPressed: () {
              print('object');
              // Navigate to analytics with profile data
              context.pushNamed(
                MyRouteNames.aiAnalytics,
                extra: {
                  'interestProfileId': widget.interestProfileId,
                  'profileName': widget.profileName,
                  'redFlags': widget.redFlags,
                  'greenFlags': widget.greenFlags,
                },
              );
            },
            tooltip: 'View Analytics',
          ),
        ],
      ),
      body: BlocConsumer<AiChatCubit, AiChatState>(
        listener: (context, state) {
          if (state is AiChatLoaded) {
            _scrollToBottom();

            if (state.errorMessage != null) {
              print(state.errorMessage);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.errorMessage!),
                  backgroundColor: Colors.red,
                  action: SnackBarAction(
                    label: 'DISMISS',
                    textColor: Colors.white,
                    onPressed: () {
                      context.read<AiChatCubit>().clearError();
                    },
                  ),
                ),
              );
            }
          }

          if (state is AiChatError) {
            print(state.message);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is AiChatLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is AiChatError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(
                    state.message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () {
                      context.read<AiChatCubit>().loadMessages(
                        widget.interestProfileId,
                      );
                    },
                    icon: const Icon(Icons.refresh),
                    label: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (state is AiChatLoaded) {
            return Column(
              children: [
                // Message list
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
                          onDelete: (messageId) {
                            _showDeleteConfirmation(messageId);
                          },
                        ),
                ),

                // Input bar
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
                    onVoicePressed: () {
                      setState(() => _isRecording = true);
                    },
                    isLoading: state.isSendingMessage,
                  ),

                // Voice recorder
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
                    onCancel: () {
                      setState(() => _isRecording = false);
                    },
                  ),
              ],
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.chat_bubble_outline, size: 80, color: Colors.grey[400]),
            const SizedBox(height: 24),
            Text(
              'Start Your Journey',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Share your thoughts and feelings about ${widget.profileName}. '
              'I\'m here to listen and help you understand your emotions.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
            const SizedBox(height: 32),
            const Text(
              '💭 Type a message below or tap the mic to speak',
              style: TextStyle(fontSize: 14, fontStyle: FontStyle.italic),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteConfirmation(String messageId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Message'),
        content: const Text(
          'Are you sure you want to delete this message? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCEL'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<AiChatCubit>().deleteMessage(messageId);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('DELETE'),
          ),
        ],
      ),
    );
  }
}
