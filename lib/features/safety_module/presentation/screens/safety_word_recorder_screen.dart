// lib/features/wake_words/presentation/screens/wake_word_recorder_screen.dart

import 'package:app/shared/widgets/app_buttons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/themes/colors.dart';
import '../../../../app/themes/text_styles.dart';
import '../../../../shared/widgets/app_bar_old.dart';
import '../../../../shared/widgets/spaces.dart';
import '../bloc/safety_word_recorder_cubit.dart';
import '../bloc/safety_word_recorder_state.dart';
import '../widgets/category_selector.dart';
import '../widgets/mic_button.dart';
import '../widgets/recording_controls.dart';
import '../widgets/review_card.dart';

class SafetyWordRecorderScreen extends StatefulWidget {
  const SafetyWordRecorderScreen({super.key});

  @override
  State<SafetyWordRecorderScreen> createState() =>
      _SafetyWordRecorderScreenState();
}

class _SafetyWordRecorderScreenState extends State<SafetyWordRecorderScreen> {
  String _category = 'sos';

  @override
  void initState() {
    super.initState();
    context.read<SafetyWordRecorderCubit>().checkModel();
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
      body: BlocConsumer<SafetyWordRecorderCubit, SafetyWordRecorderState>(
        listener: (context, state) {
          if (state is SafetyWordRecorderError) {
            _showSnackBar(state.message, error: true);
          }
          if (state is SafetyWordRecorderSaved) {
            _showSnackBar('💾 Wake word saved!');
            context.pop(); // Go back to list
          }
        },
        builder: (context, state) {
          if (state is SafetyWordRecorderCheckingModel) {
            return const Center(
              child: CircularProgressIndicator(color: MyAppColors.primary),
            );
          }

          if (state is SafetyWordRecorderModelReady && !state.isReady) {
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
              state is SafetyWordRecorderRecording ||
              state is SafetyWordRecorderProcessing ||
              state is SafetyWordRecorderSaving;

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
                                .read<SafetyWordRecorderCubit>()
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
                if (state is SafetyWordRecorderDone) ...[
                  ReviewCard(text: state.recognizedText),
                  const SizedBox(height: 10),
                ],

                // Action buttons (shown when done)
                if (state is SafetyWordRecorderDone) ...[
                  AppButtons.custom(
                    height: 55,
                    onPressed: () {
                      context.read<SafetyWordRecorderCubit>().save('user-id');
                    },
                    text: 'Save',
                  ),
                  SpaceH10(),
                  AppButtons.custom(
                    height: 55,
                    isOutlined: true,
                    onPressed: () {
                      context.read<SafetyWordRecorderCubit>().reset();
                    },
                    text: 'Try Again',
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildCenterButton(SafetyWordRecorderState state) {
    if (state is SafetyWordRecorderRecording) {
      return RecordingCountdownWidget(countdown: state.countdown);
    }

    if (state is SafetyWordRecorderProcessing) {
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

    if (state is SafetyWordRecorderDone) {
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

    if (state is SafetyWordRecorderSaving) {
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
    final isModelReady = state is SafetyWordRecorderModelReady && state.isReady;
    return MicButton(
      onTap: isModelReady
          ? () {
              context.read<SafetyWordRecorderCubit>().startRecording();
            }
          : null,
    );
  }

  Widget _buildStatusText(SafetyWordRecorderState state) {
    String text;
    Color? color;

    if (state is SafetyWordRecorderCheckingModel) {
      text = 'Checking model...';
    } else if (state is SafetyWordRecorderModelReady) {
      text = state.isReady ? 'Tap to start' : 'Model loading…';
    } else if (state is SafetyWordRecorderRecording) {
      text = 'Recording (${state.countdown}s)…';
      color = Colors.red;
    } else if (state is SafetyWordRecorderProcessing) {
      text = 'Processing…';
    } else if (state is SafetyWordRecorderDone) {
      text = 'Review and confirm';
    } else if (state is SafetyWordRecorderSaving) {
      text = 'Saving...';
    } else {
      text = 'Tap to start';
    }

    return Text(text, style: AppStyles.body2(color: color ?? Colors.black54));
  }
}
