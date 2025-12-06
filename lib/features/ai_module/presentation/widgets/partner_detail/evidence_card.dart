// lib/features/ai_module/presentation/widgets/partner_detail/evidence_card_redesigned.dart

import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../../app/themes/app_colors.dart';
import '../../../../../app/themes/app_decorations.dart';
import '../../../../../app/themes/app_spacings.dart';
import '../../../../../app/themes/app_text_styles.dart';
import '../../../../../core/utils/time_formatter.dart';
import '../../../../../shared/widgets/ai_module/app_audio_player.dart';
import '../../../../../shared/widgets/app_avatar.dart';
import '../../../../../shared/widgets/app_badge.dart';
import '../../../../../shared/widgets/app_snackbar.dart';
import '../../../../../shared/widgets/show_image.dart';
import '../../../domain/entities/evidence_entity.dart';
import '../../bloc/safety_record_cubit.dart';

class EvidenceCard extends StatelessWidget {
  final EvidenceEntity evidence;
  final bool isPlaying;
  final bool isDownloading;
  final double downloadProgress;
  final int currentPosition;
  final int totalDuration;
  final VoidCallback onPlayPause;
  final Function(double, BuildContext) onSeek;

  const EvidenceCard({
    Key? key,
    required this.evidence,
    required this.isPlaying,
    required this.isDownloading,
    required this.downloadProgress,
    required this.currentPosition,
    required this.totalDuration,
    required this.onPlayPause,
    required this.onSeek,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacings.lg),
      padding: const EdgeInsets.all(AppSpacings.lg),
      decoration: AppDecorations.card.copyWith(
        boxShadow: null,
        border: Border.all(color: AppColors.background),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MyShowImage(
            width: 56,
            height: 56,
            imageText: evidence.profileName ?? 'Unknown',
            imageUrl: evidence.profileImageUrl,
            imagePath: evidence.profileImageLocalPath,
            onTap: () => _showProfileDialog(context),
          ),
          const SizedBox(width: AppSpacings.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(context),
                const SizedBox(height: AppSpacings.lg),
                AppAudioPlayer(
                  isPlaying: isPlaying,
                  isDownloading: isDownloading,
                  isLocallyAvailable: evidence.isLocallyAvailable,
                  downloadProgress: downloadProgress,
                  currentPosition: currentPosition,
                  totalDuration: totalDuration,
                  onPlayPause: onPlayPause,
                  onSeek: onSeek,
                ),
                if (_shouldShowDownloadHint()) ...[
                  const SizedBox(height: AppSpacings.sm),
                  _buildDownloadHint(),
                ],
                const SizedBox(height: AppSpacings.lg),
                _buildFooter(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final name = evidence.profileName ?? '';

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name.isNotEmpty ? name : 'Profile: ${evidence.profileId}',
                style: AppTextStyles.h3.copyWith(fontWeight: FontWeight.normal),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: AppSpacings.xs),
              const AppBadge(text: 'Evidence', type: BadgeType.evidence),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Row(
              children: [
                Icon(
                  Icons.access_time,
                  size: 14,
                  color: AppColors.textTertiary,
                ),
                const SizedBox(width: 4),
                Text(
                  TimeFormatter.formatDate(evidence.lastModifiedAt),
                  style: AppTextStyles.caption,
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              TimeFormatter.formatTime(evidence.lastModifiedAt),
              style: AppTextStyles.caption,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        if (evidence.wakeWord.isNotEmpty)
          Row(
            children: [
              Icon(
                CupertinoIcons.checkmark_seal,
                size: 16,
                color: AppColors.success,
              ),
              const SizedBox(width: AppSpacings.xs),
              Text(
                evidence.wakeWord,
                style: AppTextStyles.label.copyWith(color: AppColors.success),
              ),
            ],
          )
        else
          const SizedBox.shrink(),
        OutlinedButton(
          onPressed: _canShare(context)
              ? () => _shareEvidence(context)
              : () => _showCannotShareMessage(context),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            side: BorderSide(color: Colors.grey.shade300),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
          ),
          child: Text(
            'Share',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade700,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  bool _shouldShowDownloadHint() {
    return !evidence.isLocallyAvailable &&
        evidence.recordingUrl != null &&
        evidence.recordingUrl!.isNotEmpty &&
        !isDownloading;
  }

  Widget _buildDownloadHint() {
    return Padding(
      padding: const EdgeInsets.only(left: 60),
      child: Row(
        children: [
          const Icon(Icons.cloud_outlined, size: 14, color: AppColors.warning),
          const SizedBox(width: 4),
          Text(
            'Tap play to download',
            style: AppTextStyles.caption.copyWith(color: AppColors.warning),
          ),
        ],
      ),
    );
  }

  bool _canShare(BuildContext context) {
    return evidence.isLocallyAvailable &&
        evidence.recordingPath != null &&
        File(evidence.recordingPath!).existsSync();
  }

  void _showCannotShareMessage(BuildContext context) {
    AppSnackbar.warning(context, 'Audio file not available locally');
  }

  void _showProfileDialog(BuildContext context) {
    final name = evidence.profileName ?? '';
    final email = evidence.profileEmail ?? '';
    final phone = evidence.profilePhone ?? '';
    final address = evidence.profileAddress ?? '';

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: AppColors.white,
        shape: RoundedRectangleBorder(borderRadius: AppDecorations.radiusLarge),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacings.xxl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Align(
                alignment: Alignment.topRight,
                child: IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(ctx),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ),
              AppAvatar(
                name: name.isNotEmpty ? name : 'Unknown',
                imageUrl: evidence.profileImageUrl,
                imagePath: evidence.profileImageLocalPath,
                size: 80,
              ),
              const SizedBox(height: AppSpacings.lg),
              Text(
                name.isNotEmpty ? name : 'Unknown Profile',
                style: AppTextStyles.h3,
              ),
              const SizedBox(height: AppSpacings.xl),
              if (email.isNotEmpty)
                _buildDetailRow(Icons.email_outlined, email),
              if (phone.isNotEmpty)
                _buildDetailRow(Icons.phone_outlined, phone),
              if (address.isNotEmpty)
                _buildDetailRow(Icons.location_on_outlined, address),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacings.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppColors.primary),
          const SizedBox(width: AppSpacings.md),
          Expanded(child: Text(value, style: AppTextStyles.bodyMedium)),
        ],
      ),
    );
  }

  Future<void> _shareEvidence(BuildContext context) async {
    try {
      final localPath = evidence.recordingPath ?? '';

      if (localPath.isEmpty || !File(localPath).existsSync()) {
        AppSnackbar.error(
          context,
          'Audio file not available locally. Please download first.',
        );
        return;
      }

      // Pause audio if it's currently playing
      if (isPlaying) {
        await context.read<EvidenceAndSosHistoryCubit>().pauseAudio();
        // Small delay to ensure audio is fully paused
        await Future.delayed(const Duration(milliseconds: 200));
      }

      final dt = evidence.lastModifiedAt;
      final formattedDate = TimeFormatter.formatFullDateTime(dt);

      final buffer = StringBuffer();
      buffer.writeln('🎙️ EVIDENCE RECORDING');
      buffer.writeln('━━━━━━━━━━━━━━━━━━━━');
      buffer.writeln();
      buffer.writeln('📅 Date: $formattedDate');
      buffer.writeln('📊 Wake Word: ${evidence.wakeWord}');
      buffer.writeln();

      if (evidence.profileName?.isNotEmpty == true ||
          evidence.profileId.isNotEmpty) {
        buffer.writeln('👤 PROFILE DETAILS');
        buffer.writeln('━━━━━━━━━━━━━━━━━━━━');
        buffer.writeln();
        if (evidence.profileName?.isNotEmpty == true) {
          buffer.writeln('Name: ${evidence.profileName}');
        }
        if (evidence.profileEmail?.isNotEmpty == true) {
          buffer.writeln('Email: ${evidence.profileEmail}');
        }
        if (evidence.profilePhone?.isNotEmpty == true) {
          buffer.writeln('Phone: ${evidence.profilePhone}');
        }
        if (evidence.profileAddress?.isNotEmpty == true) {
          buffer.writeln('Address: ${evidence.profileAddress}');
        }
        buffer.writeln();
      }

      buffer.writeln('━━━━━━━━━━━━━━━━━━━━');
      buffer.writeln('Shared via BraveHaven App');

      final xFile = XFile(localPath);
      await Share.shareXFiles(
        [xFile],
        text: buffer.toString(),
        subject:
            'Evidence Recording - ${evidence.profileName ?? evidence.profileId}',
      );
    } catch (e) {
      AppSnackbar.error(context, 'Failed to share: $e');
    }
  }
}
