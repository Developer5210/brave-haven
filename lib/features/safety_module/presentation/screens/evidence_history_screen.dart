// lib/features/safety_module/presentation/screens/evidence_history_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/themes/app_styles.dart';
import '../../../../app/themes/colors.dart';
import '../../../../shared/widgets/app_bar.dart';
import '../../../../shared/widgets/app_drop_down.dart';
import '../../../../shared/widgets/confirm_dialog.dart';
import '../../../wake_words/presentation/widgets/evidence_card.dart';
import '../../../wake_words/presentation/widgets/sos_card.dart';
import '../bloc/evidence_history_cubit.dart';
import '../bloc/evidence_history_state.dart';

class EvidenceHistoryScreen extends StatefulWidget {
  const EvidenceHistoryScreen({super.key});

  @override
  State<EvidenceHistoryScreen> createState() => _EvidenceHistoryScreenState();
}

class _EvidenceHistoryScreenState extends State<EvidenceHistoryScreen> {
  @override
  void initState() {
    super.initState();
    context.read<EvidenceHistoryCubit>().initialize();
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
      appBar: AppBarWidget(title: 'Evidence & SOS History'),
      body: BlocConsumer<EvidenceHistoryCubit, EvidenceHistoryState>(
        listener: (context, state) {
          if (state is EvidenceHistoryError) {
            _showSnackBar(state.message, error: true);
          }
        },
        builder: (context, state) {
          if (state is EvidenceHistoryLoading) {
            return const Center(
              child: CircularProgressIndicator(color: MyAppColors.primary),
            );
          }

          if (state is EvidenceHistoryError) {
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
                      context.read<EvidenceHistoryCubit>().initialize();
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (state is! EvidenceHistoryLoaded) {
            return const SizedBox();
          }

          return Column(
            children: [
              // Profile Selector
              if (state.profiles.isNotEmpty)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: AppDropdownButton<String>(
                    label: 'Filter by Interest Profile',
                    showLabel: true,
                    value: state.selectedProfileId,
                    items: state.profiles
                        .map(
                          (p) => DropdownMenuItem(
                            value: p.profileId,
                            child: Text(
                              p.name,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (profileId) {
                      context
                          .read<EvidenceHistoryCubit>()
                          .updateSelectedProfile(profileId);
                    },
                    prefixIcon: const Icon(
                      Icons.person_outline,
                      color: MyAppColors.primary,
                    ),
                    isRequired: true,
                  ),
                ),

              // Timeline
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () =>
                      context.read<EvidenceHistoryCubit>().refresh(),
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
                                  context
                                      .read<EvidenceHistoryCubit>()
                                      .playAudio(
                                        item.evidenceData!.recordingPath,
                                        item.evidenceData!.recordingUrl,
                                        item.evidenceData!.evidenceId,
                                      );
                                },
                                onDelete: () {
                                  _showDeleteConfirmation(
                                    'evidence',
                                    item.evidenceData!.evidenceId,
                                  );
                                },
                                onSeek: (dx, ctx) {
                                  if (item.evidenceData!.recordingPath !=
                                      null) {
                                    context
                                        .read<EvidenceHistoryCubit>()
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
                                    'sos',
                                    item.sosData!.sosId,
                                  );
                                },
                              );
                            }
                          },
                        ),
                ),
              ),
            ],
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
          Text(
            'Recordings for this profile will appear here',
            style: AppStyles.body3(),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(String type, String id) {
    showDialog(
      context: context,
      builder: (ctx) => ConfirmDialog(
        title: 'Delete ${type == 'evidence' ? 'Evidence' : 'SOS'}?',
        message: 'This action cannot be undone.',
        confirmText: 'Delete',
        confirmColor: MyAppColors.red,
        onConfirm: () {
          if (type == 'evidence') {
            context.read<EvidenceHistoryCubit>().deleteEvidenceById(id);
          } else {
            context.read<EvidenceHistoryCubit>().deleteSosById(id);
          }
        },
      ),
    );
  }
}
