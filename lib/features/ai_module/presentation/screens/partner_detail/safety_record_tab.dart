// lib/features/ai_module/presentation/screens/partner_detail/safety_record_tab.dart
// OPTIMIZED VERSION - Fixed initial loading

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../app/themes/app_colors.dart';
import '../../../../../app/themes/app_spacings.dart';
import '../../../../../app/themes/app_text_styles.dart';
import '../../../../../shared/widgets/app_confirm_dialog.dart';
import '../../../../../shared/widgets/app_empty_state.dart';
import '../../../../../shared/widgets/app_error_state.dart';
import '../../../../../shared/widgets/app_loading.dart';
import '../../bloc/safety_record_cubit.dart';
import '../../bloc/safety_record_state.dart';
import '../../widgets/partner_detail/evidence_card.dart';
import '../../widgets/partner_detail/sos_card.dart';

class SafetyRecordsTab extends StatefulWidget {
  final String interestProfileId;
  final String profileName;
  final bool isInitialized;

  const SafetyRecordsTab({
    Key? key,
    required this.interestProfileId,
    required this.profileName,
    this.isInitialized = false,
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

    // Show initial loading while tab is being initialized
    if (!widget.isInitialized) {
      return const AppLoadingState(message: 'Preparing...');
    }

    return BlocConsumer<EvidenceAndSosHistoryCubit, EvidenceAndSosHistoryState>(
      listener: _handleStateChanges,
      builder: (context, state) {
        // Show loading for initial state AND loading state
        if (state is EvidenceHistoryInitial ||
            state is EvidenceHistoryLoading) {
          return const AppLoadingState(message: 'Loading safety records...');
        }

        if (state is EvidenceHistoryError) {
          return AppErrorState(
            title: 'Unable to Load Records',
            message: state.message,
            onRetry: () => context
                .read<EvidenceAndSosHistoryCubit>()
                .refreshForProfile(widget.interestProfileId),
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
          color: AppColors.primary,
          child: profileTimeline.isEmpty
              ? _buildEmptyState()
              : _buildTimelineList(profileTimeline, state),
        );
      },
    );
  }

  void _handleStateChanges(
    BuildContext context,
    EvidenceAndSosHistoryState state,
  ) {
    if (state is EvidenceHistoryError) {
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

  Widget _buildTimelineList(
    List<TimelineItem> timeline,
    EvidenceHistoryLoaded state,
  ) {
    return ListView.builder(
      padding: const EdgeInsets.all(AppSpacings.lg),
      itemCount: timeline.length,
      cacheExtent: 500,
      itemBuilder: (context, index) {
        final item = timeline[index];

        if (item.type == TimelineType.evidence) {
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacings.lg),
            child: EvidenceCard(
              evidence: item.evidenceData!,
              isPlaying:
                  state.playingAudioPath == item.evidenceData!.recordingPath,
              isDownloading:
                  state.downloadingAudios[item.evidenceData!.evidenceId] ??
                  false,
              downloadProgress:
                  state.downloadProgress[item.evidenceData!.evidenceId] ?? 0.0,
              currentPosition:
                  state.audioPositions[item.evidenceData!.recordingPath] ?? 0,
              totalDuration:
                  state.audioDurations[item.evidenceData!.recordingPath] ?? 0,
              onPlayPause: () {
                context.read<EvidenceAndSosHistoryCubit>().playAudio(
                  item.evidenceData!.recordingPath,
                  item.evidenceData!.recordingUrl,
                  item.evidenceData!.evidenceId,
                );
              },
              onDelete: () =>
                  _showDeleteDialog('evidence', item.evidenceData!.evidenceId),
              onSeek: (dx, ctx) {
                if (item.evidenceData!.recordingPath != null) {
                  context.read<EvidenceAndSosHistoryCubit>().seekAudio(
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
            padding: const EdgeInsets.only(bottom: AppSpacings.lg),
            child: SosCard(
              sos: item.sosData!,
              onDelete: () => _showDeleteDialog('sos', item.sosData!.sosId),
            ),
          );
        }
      },
    );
  }

  Widget _buildEmptyState() {
    return AppEmptyState(
      icon: Icons.security,
      title: 'No Safety Records Yet',
      message:
          'Evidence recordings and SOS alerts for ${widget.profileName} will appear here.',
      infoBox: AppInfoBox(
        icon: Icons.info_outline,
        title: 'Safety records are automatically created when you:',
        message:
            '• Record evidence during interactions\n'
            '• Trigger SOS alerts in emergency situations',
        backgroundColor: AppColors.infoLight,
        iconColor: AppColors.info,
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
        confirmColor: AppColors.error,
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
