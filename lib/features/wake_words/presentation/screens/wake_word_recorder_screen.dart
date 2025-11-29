// lib/features/wake_words/presentation/screens/wake_word_recorder_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/themes/app_styles.dart';
import '../../../../app/themes/colors.dart';
import '../../../../shared/widgets/app_bar.dart';
import '../../../../shared/widgets/button.dart';
import '../../../../shared/widgets/spaces.dart';
import '../cubits/wake_word_recorder/wake_word_recorder_cubit.dart';
import '../cubits/wake_word_recorder/wake_word_recorder_state.dart';
import '../widgets/category_selector.dart';
import '../widgets/mic_button.dart';
import '../widgets/recording_controls.dart';
import '../widgets/review_card.dart';

class WakeWordRecorderScreen extends StatefulWidget {
  const WakeWordRecorderScreen({super.key});

  @override
  State<WakeWordRecorderScreen> createState() => _WakeWordRecorderScreenState();
}

class _WakeWordRecorderScreenState extends State<WakeWordRecorderScreen> {
  String _category = 'sos';

  @override
  void initState() {
    super.initState();
    context.read<WakeWordRecorderCubit>().checkModel();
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
    return Scaffold(
      appBar: AppBarWidget(title: 'Record Wake Word'),
      body: BlocConsumer<WakeWordRecorderCubit, WakeWordRecorderState>(
        listener: (context, state) {
          if (state is WakeWordRecorderError) {
            _showSnackBar(state.message, error: true);
          }
          if (state is WakeWordRecorderSaved) {
            _showSnackBar('💾 Wake word saved!');
            context.pop(); // Go back to list
          }
        },
        builder: (context, state) {
          if (state is WakeWordRecorderCheckingModel) {
            return const Center(
              child: CircularProgressIndicator(color: MyAppColors.primary),
            );
          }

          if (state is WakeWordRecorderModelReady && !state.isReady) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(color: MyAppColors.primary),
                  const SizedBox(height: 16),
                  Text('Loading model...', style: AppStyles.body2()),
                ],
              ),
            );
          }

          final busy =
              state is WakeWordRecorderRecording ||
              state is WakeWordRecorderProcessing ||
              state is WakeWordRecorderSaving;

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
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
                            context
                                .read<WakeWordRecorderCubit>()
                                .updateCategory(v);
                          }
                        },
                ),
                const SizedBox(height: 32),

                // Center button (mic/countdown/processing/done)
                Center(child: _buildCenterButton(state)),
                const SizedBox(height: 12),

                // Status text
                Center(child: _buildStatusText(state)),
                const SizedBox(height: 16),

                // Review card (shown when done)
                if (state is WakeWordRecorderDone) ...[
                  ReviewCard(text: state.recognizedText),
                  const SizedBox(height: 10),
                ],

                // Action buttons (shown when done)
                if (state is WakeWordRecorderDone) ...[
                  MyButtons.basic(
                    height: 55,
                    onPressed: () {
                      context.read<WakeWordRecorderCubit>().save('user-id');
                    },
                    title: 'Save',
                  ),
                  SpaceH10(),
                  MyButtons.outline(
                    height: 55,
                    onPressed: () {
                      context.read<WakeWordRecorderCubit>().reset();
                    },
                    title: 'Try Again',
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildCenterButton(WakeWordRecorderState state) {
    if (state is WakeWordRecorderRecording) {
      return RecordingCountdownWidget(countdown: state.countdown);
    }

    if (state is WakeWordRecorderProcessing) {
      return Container(
        height: 250,
        width: 250,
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
        height: 250,
        width: 250,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.grey,
        ),
        child: const Icon(Icons.check, size: 56, color: Colors.white),
      );
    }

    if (state is WakeWordRecorderSaving) {
      return Container(
        height: 250,
        width: 250,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: MyAppColors.primary,
        ),
        child: const Center(
          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3),
        ),
      );
    }

    // Idle state - show mic button
    final isModelReady = state is WakeWordRecorderModelReady && state.isReady;
    return MicButton(
      onTap: isModelReady
          ? () {
              context.read<WakeWordRecorderCubit>().startRecording();
            }
          : null,
    );
  }

  Widget _buildStatusText(WakeWordRecorderState state) {
    String text;
    Color? color;

    if (state is WakeWordRecorderCheckingModel) {
      text = 'Checking model...';
    } else if (state is WakeWordRecorderModelReady) {
      text = state.isReady ? 'Tap to start' : 'Model loading…';
    } else if (state is WakeWordRecorderRecording) {
      text = 'Recording (${state.countdown}s)…';
      color = Colors.red;
    } else if (state is WakeWordRecorderProcessing) {
      text = 'Processing…';
    } else if (state is WakeWordRecorderDone) {
      text = 'Review and confirm';
    } else if (state is WakeWordRecorderSaving) {
      text = 'Saving...';
    } else {
      text = 'Tap to start';
    }

    return Text(text, style: AppStyles.body2(color: color ?? Colors.black54));
  }
}
