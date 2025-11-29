import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:just_audio/just_audio.dart' as ja;
import 'package:record/record.dart';

import '../../../../app/routes/route_names.dart';
import '../../../../core/native_permission_service.dart';
import '../../../../core/service_locator.dart';
import '../../../../shared/widgets/app_bar.dart';
import '../../../interest_profiles/domain/entities/interest_profile_entity.dart';
import '../../data/models/jnl_model.dart';
import '../../domain/usecases/jnl_download_audio_uc.dart';
import '../bloc/journal_chat_cubit.dart';
import '../widgets/ai_response_card.dart';
import '../widgets/input_bar.dart';
import '../widgets/message_filters.dart';
import '../widgets/user_message_bubble.dart';

class JournalChatScreen extends StatelessWidget {
  final InterestProfileEntity profile;

  const JournalChatScreen({super.key, required this.profile});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => JournalChatCubit(profile: profile)..loadMessages(),
      child: _JournalChatScreenContent(profile: profile),
    );
  }
}

class _JournalChatScreenContent extends StatefulWidget {
  final InterestProfileEntity profile;

  const _JournalChatScreenContent({required this.profile});

  @override
  State<_JournalChatScreenContent> createState() =>
      _JournalChatScreenContentState();
}

class _JournalChatScreenContentState extends State<_JournalChatScreenContent> {
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  // Audio player
  late ja.AudioPlayer _audioPlayer;
  final Map<String, AudioPlaybackState> _audioStates = {};
  String? _currentlyPlayingPath;
  StreamSubscription<ja.PlayerState>? _playerStateSubscription;
  StreamSubscription<Duration>? _positionSubscription;

  // Audio recorder
  late AudioRecorder _recorder;
  String? _recordingPath;
  bool _isRecording = false;

  Timer? _recTicker;
  Duration _recElapsed = Duration.zero;

  MessageFilter _selectedFilter = MessageFilter.all;

  @override
  void initState() {
    super.initState();
    _initializeAudio();
  }

  void _initializeAudio() {
    // Initialize just_audio player
    _audioPlayer = ja.AudioPlayer();

    // Listen to player state changes
    _playerStateSubscription = _audioPlayer.playerStateStream.listen((state) {
      if (state.processingState == ja.ProcessingState.completed) {
        _handlePlaybackCompletion();
      }
    });

    // Listen to position changes
    _positionSubscription = _audioPlayer.positionStream.listen((position) {
      _handleDurationChanged(position.inMilliseconds);
    });

    // Initialize recorder
    _recorder = AudioRecorder();
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    _recTicker?.cancel();
    _playerStateSubscription?.cancel();
    _positionSubscription?.cancel();
    _audioPlayer.dispose();
    _recorder.dispose();
    super.dispose();
  }

  Future<void> _handlePlaybackCompletion() async {
    if (_currentlyPlayingPath != null) {
      final state = _audioStates[_currentlyPlayingPath!];
      if (state != null) state.lastPosition = 0;
      _currentlyPlayingPath = null;
      if (mounted) setState(() {});
    }
  }

  void _handleDurationChanged(int milliseconds) {
    if (_currentlyPlayingPath != null && mounted) {
      final state = _audioStates[_currentlyPlayingPath!];
      if (state != null) {
        state.lastPosition = milliseconds;
        setState(() {});
      }
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent + 120,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    });
  }

  AudioPlaybackState _getAudioState(String key) {
    return _audioStates.putIfAbsent(key, () => AudioPlaybackState());
  }

  // Recording Methods
  Future<bool> _ensureMicrophonePermission() async {
    final granted = await PermissionService.requestMicrophonePermission();
    if (!granted) {
      _showError('Microphone permission denied');
      return false;
    }

    if (Platform.isIOS) {
      final speechGranted = await PermissionService.requestSpeechPermission();
      if (!speechGranted) {
        _showError('Speech recognition permission denied');
        return false;
      }
    }

    return true;
  }

  void _startRecordingTicker() {
    _recTicker?.cancel();
    _recElapsed = Duration.zero;
    _recTicker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _recElapsed += const Duration(seconds: 1));
    });
  }

  Future<void> startRecording() async {
    if (_isRecording) return;
    if (!await _ensureMicrophonePermission()) return;

    // Check permission
    if (await _recorder.hasPermission()) {
      _recordingPath =
          '${Directory.systemTemp.path}/voice_${DateTime.now().millisecondsSinceEpoch}.m4a';

      await _recorder.start(
        const RecordConfig(
          encoder: AudioEncoder.aacLc,
          sampleRate: 44100,
          bitRate: 128000,
        ),
        path: _recordingPath!,
      );

      if (mounted) setState(() => _isRecording = true);
      _startRecordingTicker();
    }
  }

  Future<void> cancelRecording() async {
    if (!_isRecording) return;

    try {
      await _recorder.stop();
    } catch (_) {}
    _recTicker?.cancel();

    if (mounted) {
      setState(() {
        _isRecording = false;
        _recElapsed = Duration.zero;
      });
    }

    if (_recordingPath != null) {
      final f = File(_recordingPath!);
      if (await f.exists()) await f.delete();
    }
    _recordingPath = null;
  }

  Future<void> finishRecordingAndSend() async {
    if (!_isRecording) return;

    String? recordedPath;
    try {
      recordedPath = await _recorder.stop();
    } catch (e) {
      _showError('Recording stop failed');
    }
    _recTicker?.cancel();

    final elapsedMs = _recElapsed.inMilliseconds;
    if (mounted) {
      setState(() {
        _isRecording = false;
        _recElapsed = Duration.zero;
      });
    }

    if (recordedPath == null || elapsedMs < 300) {
      if (recordedPath != null) {
        final f = File(recordedPath);
        if (await f.exists()) await f.delete();
      }
      _showWarning('Recording too short');
      return;
    }

    try {
      context.read<JournalChatCubit>().sendVoiceMessage(recordedPath);
      _scrollToBottom();
    } catch (_) {
      _showError('Could not read recording');
    } finally {
      _recordingPath = null;
    }
  }

  // Audio Playback Methods
  String? _effectivePath(String? originalPath, String? messageId) {
    final state = context.read<JournalChatCubit>().state;
    if (state is JournalChatLoaded && messageId != null) {
      return state.resolvedPaths[messageId] ?? originalPath;
    }
    return originalPath;
  }

  String _audioKeyFor({
    String? messageId,
    String? localPath,
    String? voiceUrl,
  }) {
    return localPath ??
        (messageId != null
            ? 'msg:$messageId'
            : (voiceUrl != null ? 'url:$voiceUrl' : 'temp'));
  }

  Future<void> ensureLocalThenPlay(
    String? voicePath, {
    required String? messageId,
    required String? voiceUrl,
  }) async {
    String? localPath = _effectivePath(voicePath, messageId);
    final hasLocal = localPath != null && File(localPath).existsSync();

    if (!hasLocal) {
      if (voiceUrl == null || voiceUrl.isEmpty) {
        _showError('Audio not available yet.');
        return;
      }

      final downloadKey = messageId ?? voiceUrl;
      context.read<JournalChatCubit>().updateDownloadingKey(downloadKey);

      final result = await sl<DownloadMessageAudioUseCase>().call(
        param: DownloadMessageAudioParams(
          messageId: messageId ?? downloadKey,
          voiceUrl: voiceUrl,
        ),
      );

      result.fold((err) => _showError(err.message), (downloadedLocalPath) {
        if (messageId != null) {
          context.read<JournalChatCubit>().updateResolvedPath(
            messageId,
            downloadedLocalPath,
          );
        }
        localPath = downloadedLocalPath;
      });

      context.read<JournalChatCubit>().updateDownloadingKey(null);

      if (localPath == null || !File(localPath!).existsSync()) {
        _showError('Download finished but audio file not found.');
        return;
      }
    }

    await toggleAudioPlayback(localPath!);
  }

  Future<void> toggleAudioPlayback(String audioPath) async {
    final key = _audioKeyFor(localPath: audioPath);
    final audioState = _getAudioState(key);

    try {
      // If this is the currently playing file
      if (_currentlyPlayingPath == audioPath) {
        if (_audioPlayer.playing) {
          await _audioPlayer.pause();
        } else {
          await _audioPlayer.play();
        }
        if (mounted) setState(() {});
        return;
      }

      // Stop current playback if any
      if (_currentlyPlayingPath != null) {
        await _audioPlayer.stop();
      }

      _currentlyPlayingPath = audioPath;

      // Set audio source
      await _audioPlayer.setFilePath(audioPath);

      // Get duration
      final duration = _audioPlayer.duration;
      if (duration != null) {
        audioState.maxDuration = duration.inMilliseconds;
        audioState.isPrepared = true;
      }

      // Seek to last position if exists
      if (audioState.lastPosition > 0 &&
          audioState.lastPosition < audioState.maxDuration) {
        await _audioPlayer.seek(
          Duration(milliseconds: audioState.lastPosition),
        );
      }

      // Start playback
      await _audioPlayer.play();
      if (mounted) setState(() {});
    } catch (e) {
      _showError('Error playing audio: $e');
      _currentlyPlayingPath = null;
    }
  }

  Future<void> seekAudio(
    String keyOrPath,
    double dx,
    BuildContext context,
  ) async {
    final audioState = _getAudioState(keyOrPath);
    if (audioState.maxDuration == 0) return;

    final RenderBox box = context.findRenderObject() as RenderBox;
    final width = box.size.width;
    final progress = (dx / width).clamp(0.0, 1.0);
    final seekPosition = (audioState.maxDuration * progress).toInt();

    audioState.lastPosition = seekPosition;
    if (mounted) setState(() {});

    if (_currentlyPlayingPath == keyOrPath) {
      try {
        await _audioPlayer.seek(Duration(milliseconds: seekPosition));
      } catch (_) {}
    }
  }

  void _showError(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: const Color(0xFFEF4444)),
    );
  }

  void _showWarning(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: const Color(0xFFF59E0B)),
    );
  }

  void _showSuccess(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.green));
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<JournalChatCubit, JournalChatState>(
      listener: (context, state) {
        if (state is JournalChatError) {
          _showError(state.message);
        }
        if (state is JournalChatLoaded) {
          if (state.errorMessage != null) {
            _showError(state.errorMessage!);
            Future.delayed(const Duration(milliseconds: 100), () {
              if (mounted) {
                context.read<JournalChatCubit>().clearError();
              }
            });
          }
          _scrollToBottom();
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF7F8FA),
        appBar: _buildAppBar(),
        body: Column(
          children: [
            Expanded(child: _buildMessageList()),
            _buildInputSection(),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBarWidget(
      title: widget.profile.name,
      showCustomIcon: true,
      customIcon: Icons.analytics_outlined,
      customIconPressed: () => context.push(
        MyRouteNames.aiAnalysis,
        extra: {'profileId': widget.profile.profileId, 'showDropDown': false},
      ),
    );
  }

  Widget _buildMessageList() {
    return BlocBuilder<JournalChatCubit, JournalChatState>(
      builder: (context, state) {
        if (state is JournalChatLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state is JournalChatLoaded) {
          if (state.messages.isEmpty) {
            return _buildEmptyState();
          }

          final filteredMessages = _filterMessages(state.messages);

          return Column(
            children: [
              MessageFilters(
                selectedFilter: _selectedFilter,
                onFilterChanged: (filter) {
                  setState(() => _selectedFilter = filter);
                },
              ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () =>
                      context.read<JournalChatCubit>().loadMessages(),
                  child: ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                    itemCount: filteredMessages.length,
                    itemBuilder: (_, i) =>
                        _buildMessagePair(filteredMessages[i], state),
                  ),
                ),
              ),
            ],
          );
        }

        return _buildEmptyState();
      },
    );
  }

  List<dynamic> _filterMessages(List<dynamic> messages) {
    return messages.where((message) {
      final score = message.response.overallAnalysis.finalOverall;

      switch (_selectedFilter) {
        case MessageFilter.all:
          return true;
        case MessageFilter.positive:
          return score > 0.10;
        case MessageFilter.negative:
          return score < -0.10;
      }
    }).toList();
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          'Start your journal by typing or recording below.',
          style: Theme.of(
            context,
          ).textTheme.bodyLarge?.copyWith(color: Colors.black54),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget _buildMessagePair(dynamic message, JournalChatLoaded state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        UserMessageBubble(
          message: message,
          onDelete: () => _handleDelete(message),
          onRetry: () => context.read<JournalChatCubit>().retryMessage(message),
          isRetrying: state.retryingMessageId == message.messageId,
          onPlayAudio: ensureLocalThenPlay,
          audioPlayer: _audioPlayer,
          // Pass AudioPlayer instead
          currentlyPlayingPath: _currentlyPlayingPath,
          getAudioState: _getAudioState,
          effectivePath: _effectivePath,
          audioKeyFor: _audioKeyFor,
          seekAudio: seekAudio,
          downloadingKey: state.downloadingKey,
        ),
        if (message.status == MessageStatus.sent) ...[
          const SizedBox(height: 8),
          AiResponseCard(message: message),
        ],
        const SizedBox(height: 14),
      ],
    );
  }

  Future<void> _handleDelete(dynamic message) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Message'),
        content: const Text(
          'Are you sure you want to delete this message? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      context.read<JournalChatCubit>().deleteMessage(message);
      _showSuccess('Message deleted successfully');
    }
  }

  Widget _buildInputSection() {
    return InputBar(
      controller: _inputController,
      isRecording: _isRecording,
      recordingElapsed: _recElapsed,
      recorder: _recorder,
      // Pass AudioRecorder instead
      onSendText: () {
        final text = _inputController.text.trim();
        if (text.isNotEmpty) {
          context.read<JournalChatCubit>().sendTextMessage(text);
          _inputController.clear();
          _scrollToBottom();
          setState(() {});
        }
      },
      onStartRecording: startRecording,
      onCancelRecording: cancelRecording,
      onFinishRecording: finishRecordingAndSend,
      onTextChanged: () => setState(() {}),
    );
  }
}
