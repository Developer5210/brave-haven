// lib/features/wake_words/presentation/screens/evidence_and_sos_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/themes/app_styles.dart';
import '../../../../app/themes/colors.dart';
import '../../../../shared/widgets/app_bar.dart';
import '../cubits/evidence_and_sos/evidence_and_sos_cubit.dart';
import '../cubits/evidence_and_sos/evidence_and_sos_state.dart';
import '../widgets/active_recording_banner.dart';
import '../widgets/evidence_card.dart';
import '../widgets/sos_card.dart';

class EvidenceAndSosScreen extends StatefulWidget {
  const EvidenceAndSosScreen({super.key});

  @override
  State<EvidenceAndSosScreen> createState() => _EvidenceAndSosScreenState();
}

class _EvidenceAndSosScreenState extends State<EvidenceAndSosScreen> {
  @override
  void initState() {
    super.initState();
    context.read<EvidenceAndSosCubit>().initialize();
  }

  void _showSnackBar(String message, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error ? Colors.red : Colors.black87,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBarWidget(title: 'Evidence & SOS'),
      body: BlocConsumer<EvidenceAndSosCubit, EvidenceAndSosState>(
        listener: (context, state) {
          if (state is EvidenceAndSosError) {
            _showSnackBar(state.message, error: true);
          }
        },
        builder: (context, state) {
          if (state is EvidenceAndSosLoading) {
            return const Center(
              child: CircularProgressIndicator(color: MyAppColors.primary),
            );
          }

          if (state is EvidenceAndSosError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(state.message, style: AppStyles.body2()),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      context.read<EvidenceAndSosCubit>().loadAll();
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (state is! EvidenceAndSosLoaded) {
            return const SizedBox();
          }

          return RefreshIndicator(
            onRefresh: () => context.read<EvidenceAndSosCubit>().refresh(),
            child: Column(
              children: [
                // Active recording banner
                if (state.recordingStatus?.active == true)
                  ActiveRecordingBanner(
                    recordingStatus: state.recordingStatus!,
                    onSave: () => context
                        .read<EvidenceAndSosCubit>()
                        .saveCurrentRecording(),
                  ),

                // Timeline
                Expanded(
                  child: state.timeline.isEmpty
                      ? _buildEmptyState()
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: state.timeline.length,
                          itemBuilder: (context, index) {
                            final item = state.timeline[index];

                            if (item.type == TimelineType.evidence) {
                              return EvidenceCard(
                                evidence: item.evidenceData!,
                                isPlaying:
                                    state.playingAudioPath ==
                                    item.evidenceData!.recordingPath,
                                isDownloading:
                                    state.downloadingAudios[item
                                        .evidenceData!
                                        .evidenceId] ??
                                    false,
                                downloadProgress:
                                    state.downloadProgress[item
                                        .evidenceData!
                                        .evidenceId] ??
                                    0.0,
                                currentPosition:
                                    state.audioPositions[item
                                        .evidenceData!
                                        .recordingPath] ??
                                    0,
                                totalDuration:
                                    state.audioDurations[item
                                        .evidenceData!
                                        .recordingPath] ??
                                    0,
                                onPlayPause: () {
                                  context.read<EvidenceAndSosCubit>().playAudio(
                                    item.evidenceData!.recordingPath,
                                    item.evidenceData!.recordingUrl,
                                    item.evidenceData!.evidenceId,
                                  );
                                },
                                onDelete: () {
                                  _showDeleteConfirmation(
                                    context,
                                    'evidence',
                                    item.evidenceData!.evidenceId,
                                  );
                                },
                                onSeek: (dx, ctx) {
                                  if (item.evidenceData!.recordingPath !=
                                      null) {
                                    context
                                        .read<EvidenceAndSosCubit>()
                                        .seekAudio(
                                          item.evidenceData!.recordingPath!,
                                          dx,
                                          ctx,
                                        );
                                  }
                                },
                              );
                            } else {
                              return SosCard(
                                sos: item.sosData!,
                                onDelete: () {
                                  _showDeleteConfirmation(
                                    context,
                                    'sos',
                                    item.sosData!.sosId,
                                  );
                                },
                              );
                            }
                          },
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.folder_open, size: 64, color: Colors.black26),
          const SizedBox(height: 16),
          Text('No evidence or SOS yet', style: AppStyles.body()),
          const SizedBox(height: 8),
          Text('Recordings will appear here', style: AppStyles.body3()),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, String type, String id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete ${type == 'evidence' ? 'Evidence' : 'SOS'}?'),
        content: const Text('This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              if (type == 'evidence') {
                context.read<EvidenceAndSosCubit>().deleteEvidenceById(id);
              } else {
                context.read<EvidenceAndSosCubit>().deleteSosById(id);
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
