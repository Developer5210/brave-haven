// lib/features/ai_module/presentation/screens/tabs/safety_records_tab.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../app/themes/app_styles.dart';
import '../../../../../app/themes/colors.dart';
import '../../../../../shared/widgets/confirm_dialog.dart';
import '../../bloc/safety_record_cubit.dart';
import '../../bloc/safety_record_state.dart';
import '../../widgets/evidence_and_sos_history_screen/evidence_card.dart';
import '../../widgets/evidence_and_sos_history_screen/sos_card.dart';

class SafetyRecordsTab extends StatefulWidget {
  final String interestProfileId;
  final String profileName;

  const SafetyRecordsTab({
    Key? key,
    required this.interestProfileId,
    required this.profileName,
  }) : super(key: key);

  @override
  State<SafetyRecordsTab> createState() => _SafetyRecordsTabState();
}

class _SafetyRecordsTabState extends State<SafetyRecordsTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return BlocConsumer<EvidenceAndSosHistoryCubit, EvidenceAndSosHistoryState>(
      listener: (context, state) {
        if (state is EvidenceHistoryError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: Colors.red,
              behavior: SnackBarBehavior.floating,
            ),
          );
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
                  onPressed: () => context
                      .read<EvidenceAndSosHistoryCubit>()
                      .refreshForProfile(widget.interestProfileId),
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        if (state is! EvidenceHistoryLoaded) {
          return const SizedBox.shrink();
        }

        // Filter timeline for this profile
        final profileTimeline = state.timeline
            .where(
              (item) =>
                  (item.evidenceData?.profileId == widget.interestProfileId) ||
                  (item.sosData?.profileId == widget.interestProfileId),
            )
            .toList();

        return RefreshIndicator(
          onRefresh: () => context
              .read<EvidenceAndSosHistoryCubit>()
              .refreshForProfile(widget.interestProfileId),
          child: profileTimeline.isEmpty
              ? _buildEmptyState()
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: profileTimeline.length,
                  itemBuilder: (context, index) {
                    final item = profileTimeline[index];

                    if (item.type == TimelineType.evidence) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: EvidenceCard(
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
                                .read<EvidenceAndSosHistoryCubit>()
                                .playAudio(
                                  item.evidenceData!.recordingPath,
                                  item.evidenceData!.recordingUrl,
                                  item.evidenceData!.evidenceId,
                                );
                          },
                          onDelete: () => _showDeleteDialog(
                            'evidence',
                            item.evidenceData!.evidenceId,
                          ),
                          onSeek: (dx, ctx) {
                            if (item.evidenceData!.recordingPath != null) {
                              context
                                  .read<EvidenceAndSosHistoryCubit>()
                                  .seekAudio(
                                    item.evidenceData!.recordingPath!,
                                    dx,
                                    ctx,
                                  );
                            }
                          },
                        ),
                      );
                    } else {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: SosCard(
                          sos: item.sosData!,
                          onDelete: () =>
                              _showDeleteDialog('sos', item.sosData!.sosId),
                        ),
                      );
                    }
                  },
                ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.security, size: 80, color: Colors.grey[400]),
            const SizedBox(height: 24),
            Text(
              'No Safety Records Yet',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Evidence recordings and SOS alerts for ${widget.profileName} will appear here.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
            const SizedBox(height: 32),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue.withOpacity(0.3)),
              ),
              child: Column(
                children: [
                  Icon(Icons.info_outline, color: Colors.blue[700], size: 32),
                  const SizedBox(height: 12),
                  Text(
                    'Safety records are automatically created when you:',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.blue[700],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '• Record evidence during interactions\n'
                    '• Trigger SOS alerts in emergency situations',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: Colors.grey[700]),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteDialog(String type, String id) {
    showDialog(
      context: context,
      builder: (ctx) => ConfirmDialog(
        title: 'Delete ${type == 'evidence' ? 'Evidence' : 'SOS'}?',
        message: 'This action cannot be undone.',
        confirmText: 'Delete',
        confirmColor: MyAppColors.red,
        onConfirm: () {
          if (type == 'evidence') {
            context.read<EvidenceAndSosHistoryCubit>().deleteEvidenceById(id);
          } else {
            context.read<EvidenceAndSosHistoryCubit>().deleteSosById(id);
          }
        },
      ),
    );
  }
}
