// lib/features/ai_module/presentation/widgets/partner_detail/evidence_card.dart

import 'dart:io';

import 'package:app/shared/widgets/show_image.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../../app/themes/app_styles.dart';
import '../../../../../app/themes/colors.dart';
import '../../../../../core/constants/assets.dart';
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

      if (localPath.isEmpty || !File(localPath).existsSync()) {
        _showSnackBar(
          context,
          'Audio file not available locally. Please download first.',
          error: true,
        );
        return;
      }

      final dt = evidence.lastModifiedAt;
      final formattedDate =
          '${dt.day}/${dt.month}/${dt.year} at ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';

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

  String _formatDateTime(DateTime dt) {
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    final hour = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
    final period = dt.hour >= 12 ? 'PM' : 'AM';

    return '${months[dt.month - 1]} ${dt.day.toString().padLeft(2, '0')}, ${dt.year}';
  }

  String _formatTime(DateTime dt) {
    final hour = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
    final period = dt.hour >= 12 ? 'PM' : 'AM';

    return '${hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')} $period';
  }

  @override
  Widget build(BuildContext context) {
    final name = evidence.profileName ?? '';
    final dt = evidence.lastModifiedAt;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header with avatar, name, and date/time
          Row(
            children: [
              GestureDetector(
                onTap: () => _showProfileDetails(context),
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFFB8A5E3),
                  ),
                  child: Center(
                    child: Text(
                      name.isNotEmpty
                          ? name.substring(0, 1).toUpperCase()
                          : '?',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name.isNotEmpty ? name : 'Profile: ${evidence.profileId}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1A1A1A),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFD4F4E7),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'Evidence',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF00A86B),
                        ),
                      ),
                    ),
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
                        color: Colors.grey.shade400,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _formatDateTime(dt),
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _formatTime(dt),
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Audio Player Row
          Row(
            children: [
              // Play/Pause Button
              if (isDownloading)
                Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 48,
                      height: 48,
                      child: CircularProgressIndicator(
                        value: downloadProgress,
                        strokeWidth: 3,
                        color: const Color(0xFF8B7FD4),
                      ),
                    ),
                    Text(
                      '${(downloadProgress * 100).toInt()}%',
                      style: const TextStyle(fontSize: 9),
                    ),
                  ],
                )
              else
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: const Color(0xFF8B7FD4),
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    icon: Icon(
                      !evidence.isLocallyAvailable
                          ? Icons.cloud_download_outlined
                          : (isPlaying ? Icons.pause : Icons.play_arrow),
                      color: Colors.white,
                      size: 24,
                    ),
                    onPressed: onPlayPause,
                  ),
                ),

              const SizedBox(width: 12),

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
                      final prog = max > 0 ? (cur / max).clamp(0.0, 1.0) : 0.0;
                      final thumbX = radius + (trackW * prog);

                      return GestureDetector(
                        onTapDown: evidence.isLocallyAvailable
                            ? (details) =>
                                  onSeek(details.localPosition.dx, seekContext)
                            : null,
                        onHorizontalDragUpdate: evidence.isLocallyAvailable
                            ? (details) =>
                                  onSeek(details.localPosition.dx, seekContext)
                            : null,
                        child: Stack(
                          alignment: Alignment.centerLeft,
                          children: [
                            Positioned(
                              left: radius,
                              right: radius,
                              child: Container(
                                height: 6,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE8E4F5),
                                  borderRadius: BorderRadius.circular(3),
                                ),
                              ),
                            ),
                            Positioned(
                              left: radius,
                              child: Container(
                                width: trackW * prog,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF8B7FD4),
                                  borderRadius: BorderRadius.circular(3),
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
                                    color: const Color(0xFF8B7FD4),
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.15),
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

              // Time display
              Text(
                totalDuration > 0
                    ? _formatDuration(totalDuration)
                    : _formatDuration(currentPosition),
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),

          // Download indicator
          if (!evidence.isLocallyAvailable &&
              evidence.recordingUrl != null &&
              evidence.recordingUrl!.isNotEmpty &&
              !isDownloading)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                children: [
                  const SizedBox(width: 60), // Align with seekbar
                  const Icon(
                    Icons.cloud_outlined,
                    size: 14,
                    color: Colors.orange,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Tap play to download',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.orange.shade700,
                    ),
                  ),
                ],
              ),
            ),

          const SizedBox(height: 16),

          // Wake Word and Share Button Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Wake Word
              if (evidence.wakeWord.isNotEmpty)
                Row(
                  children: [
                    Icon(
                      Icons.check_circle,
                      size: 16,
                      color: const Color(0xFF00A86B),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      evidence.wakeWord,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF00A86B),
                      ),
                    ),
                  ],
                )
              else
                const SizedBox.shrink(),

              // Share Button
              OutlinedButton(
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
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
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
          ),
        ],
      ),
    );
  }
}
