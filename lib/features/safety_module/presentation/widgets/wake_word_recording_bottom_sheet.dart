// lib/features/safety_module/presentation/widgets/wake_word_recording_bottom_sheet.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/themes/app_styles.dart';
import '../../../../app/themes/colors.dart';
import '../../../../shared/widgets/button.dart';
import '../../../../shared/widgets/spaces.dart';
import '../../../wake_words/presentation/cubits/wake_word_manager/wake_word_manager_cubit.dart';
import '../../../wake_words/presentation/cubits/wake_word_manager/wake_word_manager_state.dart';
import '../../../wake_words/presentation/cubits/wake_word_recorder/wake_word_recorder_cubit.dart';
import '../../../wake_words/presentation/cubits/wake_word_recorder/wake_word_recorder_state.dart';
import '../../../wake_words/presentation/widgets/category_selector.dart';
import '../../../wake_words/presentation/widgets/mic_button.dart';
import '../../../wake_words/presentation/widgets/recording_controls.dart';
import '../../../wake_words/presentation/widgets/review_card.dart';
import '../../../wake_words/presentation/widgets/wake_word_list.dart';

class WakeWordRecordingBottomSheet extends StatefulWidget {
  const WakeWordRecordingBottomSheet({super.key});

  @override
  State<WakeWordRecordingBottomSheet> createState() =>
      _WakeWordRecordingBottomSheetState();
}

class _WakeWordRecordingBottomSheetState
    extends State<WakeWordRecordingBottomSheet> {
  String _category = 'sos';

  @override
  void initState() {
    super.initState();
    // Initialize cubits
    context.read<WakeWordRecorderCubit>().checkModel();
    context.read<WakeWordManagerCubit>().loadWakeWords();
  }

  void _showSnackBar(String message, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: error ? Colors.red : Colors.black87,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.9,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: MyAppColors.lightGrey.withOpacity(0.3),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(20),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text('Wake Words', style: AppStyles.subHeading()),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ),

          // Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Recording Section
                  _buildRecorderSection(),

                  const SizedBox(height: 24),
                  const Divider(),
                  const SizedBox(height: 16),

                  // List Section
                  Text(
                    'Your Wake Words',
                    style: AppStyles.body(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 12),
                  _buildListSection(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecorderSection() {
    return BlocConsumer<WakeWordRecorderCubit, WakeWordRecorderState>(
      listener: (context, state) {
        if (state is WakeWordRecorderError) {
          _showSnackBar(state.message, error: true);
        }
        if (state is WakeWordRecorderSaved) {
          _showSnackBar('Wake word saved!');
          // Reload list
          context.read<WakeWordManagerCubit>().refreshWakeWords();
        }
      },
      builder: (context, state) {
        final busy =
            state is WakeWordRecorderRecording ||
            state is WakeWordRecorderProcessing ||
            state is WakeWordRecorderSaving;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Category selector
            CategorySelector(
              value: _category,
              onChanged: busy
                  ? null
                  : (v) {
                      if (v != null) {
                        setState(() => _category = v);
                        context.read<WakeWordRecorderCubit>().updateCategory(v);
                      }
                    },
            ),
            const SizedBox(height: 24),

            // Center button
            Center(child: _buildCenterButton(state)),
            const SizedBox(height: 12),

            // Status text
            Center(child: _buildStatusText(state)),
            const SizedBox(height: 16),

            // Review card
            if (state is WakeWordRecorderDone) ...[
              ReviewCard(text: state.recognizedText),
              const SizedBox(height: 10),
            ],

            // Action buttons
            if (state is WakeWordRecorderDone) ...[
              MyButtons.basic(
                height: 50,
                onPressed: () {
                  context.read<WakeWordRecorderCubit>().save('user-id');
                },
                title: 'Save',
              ),
              SpaceH10(),
              MyButtons.outline(
                height: 50,
                onPressed: () {
                  context.read<WakeWordRecorderCubit>().reset();
                },
                title: 'Try Again',
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _buildCenterButton(WakeWordRecorderState state) {
    if (state is WakeWordRecorderRecording) {
      return RecordingCountdownWidget(countdown: state.countdown);
    }

    if (state is WakeWordRecorderProcessing) {
      return Container(
        height: 200,
        width: 200,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.grey,
        ),
        child: const Center(
          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3),
        ),
      );
    }

    if (state is WakeWordRecorderDone) {
      return Container(
        height: 200,
        width: 200,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.grey,
        ),
        child: const Icon(Icons.check, size: 56, color: Colors.white),
      );
    }

    if (state is WakeWordRecorderSaving) {
      return Container(
        height: 200,
        width: 200,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: MyAppColors.primary,
        ),
        child: const Center(
          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3),
        ),
      );
    }

    // Idle - show mic button
    final isModelReady = state is WakeWordRecorderModelReady && state.isReady;
    return SizedBox(
      height: 200,
      width: 200,
      child: MicButton(
        onTap: isModelReady
            ? () {
                context.read<WakeWordRecorderCubit>().startRecording();
              }
            : null,
      ),
    );
  }

  Widget _buildStatusText(WakeWordRecorderState state) {
    String text;
    Color? color;

    if (state is WakeWordRecorderCheckingModel) {
      text = 'Checking model...';
    } else if (state is WakeWordRecorderModelReady) {
      text = state.isReady ? 'Tap to start recording' : 'Model loading...';
    } else if (state is WakeWordRecorderRecording) {
      text = 'Recording (${state.countdown}s)...';
      color = Colors.red;
    } else if (state is WakeWordRecorderProcessing) {
      text = 'Processing...';
    } else if (state is WakeWordRecorderDone) {
      text = 'Review and confirm';
    } else if (state is WakeWordRecorderSaving) {
      text = 'Saving...';
    } else {
      text = 'Tap to start';
    }

    return Text(text, style: AppStyles.body2(color: color ?? Colors.black54));
  }

  Widget _buildListSection() {
    return BlocBuilder<WakeWordManagerCubit, WakeWordManagerState>(
      builder: (context, state) {
        if (state is WakeWordManagerLoading) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24.0),
              child: CircularProgressIndicator(color: MyAppColors.primary),
            ),
          );
        }

        if (state is WakeWordManagerError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  Text(state.message, style: AppStyles.body3()),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () {
                      context.read<WakeWordManagerCubit>().loadWakeWords();
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        }

        if (state is WakeWordManagerLoaded) {
          if (state.wakeWords.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    const Icon(Icons.mic_off, size: 48, color: Colors.black26),
                    const SizedBox(height: 8),
                    Text('No wake words yet', style: AppStyles.body3()),
                  ],
                ),
              ),
            );
          }

          return WakeWordList(
            wakeWords: state.wakeWords,
            playingWakeWordId: state.playingWakeWordId,
            downloadingWakeWordId: state.downloadingWakeWordId,
          );
        }

        return const SizedBox();
      },
    );
  }
}
