import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../app/themes/ai_module_colors.dart';
import '../../../../../app/themes/ai_module_spacings.dart';
import '../../../../../app/themes/ai_module_text_styles.dart';
import '../../../../../shared/widgets/confirm_dialog.dart';
import '../../bloc/safety_record_cubit.dart';
import '../../bloc/safety_record_state.dart';
import '../../widgets/partner_detail/evidence_card.dart';
import '../../widgets/partner_detail/sos_card.dart';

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
        if (state is EvidenceHistoryLoading) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(color: AiModuleColors.primary),
                const SizedBox(height: AiModuleSpacings.lg),
                Text(
                  'Loading safety records...',
                  style: AiModuleTextStyles.bodyMedium.copyWith(
                    color: AiModuleColors.textSecondary,
                  ),
                ),
              ],
            ),
          );
        }

        if (state is EvidenceHistoryError) {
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
                    'Unable to Load Records',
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
                  ElevatedButton(
                    onPressed: () => context
                        .read<EvidenceAndSosHistoryCubit>()
                        .refreshForProfile(widget.interestProfileId),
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
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        }

        if (state is! EvidenceHistoryLoaded) {
          return const SizedBox.shrink();
        }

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
          color: AiModuleColors.primary,
          child: profileTimeline.isEmpty
              ? _buildEmptyState()
              : ListView.builder(
                  padding: const EdgeInsets.all(AiModuleSpacings.lg),
                  itemCount: profileTimeline.length,
                  itemBuilder: (context, index) {
                    final item = profileTimeline[index];

                    if (item.type == TimelineType.evidence) {
                      return Padding(
                        padding: const EdgeInsets.only(
                          bottom: AiModuleSpacings.lg,
                        ),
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
                        padding: const EdgeInsets.only(
                          bottom: AiModuleSpacings.lg,
                        ),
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
        padding: const EdgeInsets.all(AiModuleSpacings.xxxl),
        physics: const AlwaysScrollableScrollPhysics(),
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
                Icons.security,
                size: 64,
                color: AiModuleColors.primary,
              ),
            ),
            const SizedBox(height: AiModuleSpacings.xxl),
            Text(
              'No Safety Records Yet',
              style: AiModuleTextStyles.h2.copyWith(
                color: AiModuleColors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AiModuleSpacings.md),
            Text(
              'Evidence recordings and SOS alerts for ${widget.profileName} will appear here.',
              textAlign: TextAlign.center,
              style: AiModuleTextStyles.bodyMedium.copyWith(
                color: AiModuleColors.textSecondary,
              ),
            ),
            const SizedBox(height: AiModuleSpacings.xxxl),
            Container(
              padding: const EdgeInsets.all(AiModuleSpacings.xl),
              decoration: BoxDecoration(
                color: AiModuleColors.infoLight,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: AiModuleColors.info,
                    size: AiModuleSpacings.iconXLarge,
                  ),
                  const SizedBox(height: AiModuleSpacings.md),
                  Text(
                    'Safety records are automatically created when you:',
                    textAlign: TextAlign.center,
                    style: AiModuleTextStyles.labelBold.copyWith(
                      color: AiModuleColors.info,
                    ),
                  ),
                  const SizedBox(height: AiModuleSpacings.sm),
                  Text(
                    '• Record evidence during interactions\n'
                    '• Trigger SOS alerts in emergency situations',
                    textAlign: TextAlign.center,
                    style: AiModuleTextStyles.bodySmall.copyWith(
                      color: AiModuleColors.info,
                      height: 1.6,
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

  void _showDeleteDialog(String type, String id) {
    showDialog(
      context: context,
      builder: (ctx) => ConfirmDialog(
        title: 'Delete ${type == 'evidence' ? 'Evidence' : 'SOS'}?',
        message: 'This action cannot be undone.',
        confirmText: 'Delete',
        confirmColor: AiModuleColors.error,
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
