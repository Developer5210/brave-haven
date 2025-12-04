// lib/features/wake_words/presentation/widgets/evidence_card.dart

import 'dart:io';

import 'package:app/shared/widgets/show_image.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../../app/themes/app_styles.dart';
import '../../../../../app/themes/colors.dart';
import '../../../../../core/constants/assets.dart';
import '../../../../../shared/widgets/button.dart';
import '../../../../../shared/widgets/card_widget.dart';
import '../../../../../shared/widgets/date_icon.dart';
import '../../../../../shared/widgets/spaces.dart';
import '../../../domain/entities/evidence_entity.dart';

class EvidenceCard extends StatelessWidget {
  final EvidenceEntity evidence;
  final bool isPlaying;
  final bool isDownloading;
  final double downloadProgress;
  final int currentPosition; // in milliseconds
  final int totalDuration; // in milliseconds
  final VoidCallback onPlayPause;
  final VoidCallback onDelete;
  final Function(double dx, BuildContext context) onSeek;

  const EvidenceCard({
    super.key,
    required this.evidence,
    required this.isPlaying,
    required this.isDownloading,
    required this.downloadProgress,
    required this.currentPosition,
    required this.totalDuration,
    required this.onPlayPause,
    required this.onDelete,
    required this.onSeek,
  });

  String _formatDuration(int milliseconds) {
    final seconds = milliseconds ~/ 1000;
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    final secs = seconds % 60;

    if (hours > 0) {
      return '${hours.toString().padLeft(1, '0')}:${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(1, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  void _showSnackBar(
    BuildContext context,
    String message, {
    bool error = false,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error ? Colors.red : Colors.black87,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showProfileDetails(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: MyAppColors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Align(
                alignment: Alignment.topRight,
                child: GestureDetector(
                  onTap: () => Navigator.pop(ctx),
                  child: const Icon(Icons.close),
                ),
              ),
              Center(
                child: MyShowImage(
                  imagePath: evidence.profileImageLocalPath,
                  imageUrl: evidence.profileImageUrl,
                  imageAsset: MyAssets.interestProfileCircle,
                ),
                // child: Avatar(
                //   initial: evidence.profileName?.isNotEmpty == true
                //       ? evidence.profileName!.substring(0, 1).toUpperCase()
                //       : '?',
                // ),
              ),
              const SizedBox(height: 16),
              Text(
                evidence.profileName?.isNotEmpty == true
                    ? evidence.profileName!
                    : 'Unknown Profile',
                style: AppStyles.body(),
              ),
              const SizedBox(height: 20),
              if (evidence.profileEmail?.isNotEmpty == true)
                _detailRow(
                  Icons.email_outlined,
                  'Email',
                  evidence.profileEmail!,
                ),
              if (evidence.profilePhone?.isNotEmpty == true)
                _detailRow(
                  Icons.phone_outlined,
                  'Phone',
                  evidence.profilePhone!,
                ),
              if (evidence.profileAddress?.isNotEmpty == true)
                _detailRow(
                  Icons.location_on_outlined,
                  'Address',
                  evidence.profileAddress!,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _detailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: MyAppColors.primary),
          const SizedBox(width: 12),
          Expanded(child: Text(value, style: AppStyles.body2())),
        ],
      ),
    );
  }

  Future<void> _shareEvidence(BuildContext context) async {
    try {
      final localPath = evidence.recordingPath ?? '';

      // Check if file exists locally
      if (localPath.isEmpty || !File(localPath).existsSync()) {
        _showSnackBar(
          context,
          'Audio file not available locally. Please download first.',
          error: true,
        );
        return;
      }

      // Format the date
      final dt = evidence.lastModifiedAt;
      final formattedDate =
          '${dt.day}/${dt.month}/${dt.year} at ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';

      // Build formatted message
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
        } else {
          buffer.writeln('Profile ID: ${evidence.profileId}');
        }
        if (evidence.profileGender?.isNotEmpty == true) {
          buffer.writeln('Gender: ${evidence.profileGender}');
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

      // Share the audio file with text
      final xFile = XFile(localPath);
      await Share.shareXFiles(
        [xFile],
        text: buffer.toString(),
        subject:
            'Evidence Recording - ${evidence.profileName?.isNotEmpty == true ? evidence.profileName : evidence.profileId}',
      );
    } catch (e) {
      _showSnackBar(context, 'Failed to share: $e', error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final name = evidence.profileName ?? '';
    final whenIso = evidence.lastModifiedAt.toIso8601String();

    return CardWidget(
      padding: 10,
      margin: EdgeInsets.only(bottom: 12),
      child: Column(
        children: [
          ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            leading: GestureDetector(
              onTap: () => _showProfileDetails(context),
              child: MyShowImage(
                imagePath: evidence.profileImageLocalPath,
                imageUrl: evidence.profileImageUrl,
                imageAsset: MyAssets.interestProfileCircle,
              ),
              // child: Avatar(
              //   initial: name.isNotEmpty
              //       ? name.substring(0, 1).toUpperCase()
              //       : '?',
              // ),
            ),
            title: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name.isNotEmpty
                            ? name
                            : 'Profile: ${evidence.profileId}',
                        overflow: TextOverflow.ellipsis,
                        style: AppStyles.body(),
                        maxLines: 1,
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Evidence',
                          style: AppStyles.body3(color: Colors.blue),
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DateIcon(isDate: true, date: whenIso, isString: true),
                    SpaceH4(),
                    DateIcon(isDate: false, date: whenIso, isString: true),
                  ],
                ),
              ],
            ),
          ),

          // Audio player with download indicator
          CardWidget(
            padding: 10,
            color: MyAppColors.lightBlue2,
            child: Column(
              children: [
                Row(
                  children: [
                    // Play/Download button
                    if (isDownloading)
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            width: 36,
                            height: 36,
                            child: CircularProgressIndicator(
                              value: downloadProgress,
                              strokeWidth: 3,
                              color: MyAppColors.primary,
                            ),
                          ),
                          Text(
                            '${(downloadProgress * 100).toInt()}%',
                            style: const TextStyle(fontSize: 8),
                          ),
                        ],
                      )
                    else
                      IconButton(
                        tooltip: evidence.isLocallyAvailable
                            ? (isPlaying ? 'Pause' : 'Play')
                            : 'Download & Play',
                        icon: Icon(
                          !evidence.isLocallyAvailable
                              ? Icons.cloud_download
                              : (isPlaying
                                    ? Icons.pause_circle
                                    : Icons.play_circle),
                          color: MyAppColors.primary,
                          size: 36,
                        ),
                        onPressed: onPlayPause,
                      ),

                    // Seekbar
                    Expanded(
                      child: SizedBox(
                        height: 24,
                        child: LayoutBuilder(
                          builder: (seekContext, constraints) {
                            final radius = 6.0;
                            final trackW = constraints.maxWidth - (radius * 2);
                            final max = totalDuration;
                            final cur = currentPosition;
                            final prog = max > 0
                                ? (cur / max).clamp(0.0, 1.0)
                                : 0.0;
                            final thumbX = radius + (trackW * prog);

                            return GestureDetector(
                              onTapDown: evidence.isLocallyAvailable
                                  ? (details) => onSeek(
                                      details.localPosition.dx,
                                      seekContext,
                                    )
                                  : null,
                              onHorizontalDragUpdate:
                                  evidence.isLocallyAvailable
                                  ? (details) => onSeek(
                                      details.localPosition.dx,
                                      seekContext,
                                    )
                                  : null,
                              child: Stack(
                                alignment: Alignment.centerLeft,
                                children: [
                                  Positioned(
                                    left: radius,
                                    right: radius,
                                    child: Container(
                                      height: 4,
                                      decoration: BoxDecoration(
                                        color: Colors.black12,
                                        borderRadius: BorderRadius.circular(2),
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    left: radius,
                                    child: Container(
                                      width: trackW * prog,
                                      height: 4,
                                      decoration: BoxDecoration(
                                        color: MyAppColors.primary,
                                        borderRadius: BorderRadius.circular(2),
                                      ),
                                    ),
                                  ),
                                  if (max > 0)
                                    Positioned(
                                      left: thumbX - radius,
                                      child: Container(
                                        width: radius * 2,
                                        height: radius * 2,
                                        decoration: BoxDecoration(
                                          color: MyAppColors.primary,
                                          shape: BoxShape.circle,
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.black.withOpacity(
                                                0.2,
                                              ),
                                              blurRadius: 4,
                                              offset: const Offset(0, 2),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      _formatDuration(currentPosition),
                      style: AppStyles.body3(color: MyAppColors.themeText),
                    ),
                    if (totalDuration > 0) ...[
                      const Text(
                        ' / ',
                        style: TextStyle(color: Colors.black26, fontSize: 12),
                      ),
                      Text(
                        _formatDuration(totalDuration),
                        style: AppStyles.body3(),
                      ),
                    ],
                  ],
                ),

                // Download status indicator
                if (!evidence.isLocallyAvailable &&
                    evidence.recordingUrl != null &&
                    evidence.recordingUrl!.isNotEmpty &&
                    !isDownloading)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.cloud_outlined,
                          size: 14,
                          color: Colors.orange,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Tap play to download',
                          style: AppStyles.body3(color: Colors.orange),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),

          // Wake Word and Share Button Row
          SpaceH10(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Wake Word
              if (evidence.wakeWord.isNotEmpty)
                Row(
                  children: [
                    const Icon(Icons.mic, size: 14, color: MyAppColors.green),
                    const SizedBox(width: 4),
                    Text(
                      evidence.wakeWord,
                      style: AppStyles.body3(color: Colors.green),
                    ),
                  ],
                )
              else
                const SizedBox.shrink(),

              // Share Button
              MyButtons.outlineSmall(
                height: 36,
                textSize: 11,
                width: 100,
                title: 'Share',
                onPressed:
                    evidence.isLocallyAvailable &&
                        evidence.recordingPath != null &&
                        File(evidence.recordingPath!).existsSync()
                    ? () => _shareEvidence(context)
                    : () {
                        _showSnackBar(
                          context,
                          'Audio file not available locally',
                          error: true,
                        );
                      },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
