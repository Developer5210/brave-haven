// lib/features/ai_module/presentation/widgets/partner_detail/sos_card.dart

import 'package:app/shared/widgets/show_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../../app/themes/app_styles.dart';
import '../../../../../app/themes/colors.dart';
import '../../../../../core/constants/assets.dart';
import '../../../data/models/sos_recipient_model.dart';
import '../../../domain/entities/sos_entity.dart';

class SosCard extends StatelessWidget {
  final SosEntity sos;
  final VoidCallback onDelete;

  const SosCard({super.key, required this.sos, required this.onDelete});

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

    return '${months[dt.month - 1]} ${dt.day.toString().padLeft(2, '0')}, ${dt.year}';
  }

  String _formatTime(DateTime dt) {
    final hour = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
    final period = dt.hour >= 12 ? 'PM' : 'AM';

    return '${hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')} $period';
  }

  @override
  Widget build(BuildContext context) {
    final profileId = sos.profileId;
    final name = sos.profileName ?? '';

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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with avatar, name, and date/time
          Row(
            children: [
              Stack(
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
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.orange.shade600,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: Icon(
                        Icons.warning_rounded,
                        color: Colors.white,
                        size: 12,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name.isNotEmpty ? name : 'Profile: $profileId',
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
                        color: const Color(0xFFFFE5E5),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'SOS',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.red.shade700,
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
                        _formatDateTime(sos.lastModifiedAt),
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _formatTime(sos.lastModifiedAt),
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Wake Word
          if (sos.wakeWord.isNotEmpty) ...[
            Row(
              children: [
                Icon(
                  Icons.warning_rounded,
                  size: 16,
                  color: Colors.red.shade600,
                ),
                const SizedBox(width: 6),
                Text(
                  sos.wakeWord,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.red.shade700,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
          ],

          // Recipients Count
          Row(
            children: [
              Icon(Icons.people_outline, size: 16, color: Colors.grey.shade600),
              const SizedBox(width: 6),
              Text(
                'Sent to ${sos.recipients.length} contact${sos.recipients.length != 1 ? 's' : ''}',
                style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Location
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.location_on_outlined,
                size: 16,
                color: Colors.grey.shade600,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  sos.locationAddress != null && sos.locationAddress!.isNotEmpty
                      ? sos.locationAddress!
                      : 'Lat: ${sos.locationLat.toStringAsFixed(4)}, Lng: ${sos.locationLng.toStringAsFixed(4)}',
                  style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // View Details Button
          Center(
            child: OutlinedButton(
              onPressed: () => _showSosSummaryDialog(context),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 48,
                  vertical: 12,
                ),
                side: BorderSide(color: const Color(0xFF8B7FD4), width: 1.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
              child: Text(
                'View Details',
                style: TextStyle(
                  fontSize: 14,
                  color: const Color(0xFF8B7FD4),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showProfileDetails(BuildContext context) {
    final name = sos.profileName ?? '';
    final email = sos.profileEmail ?? '';
    final phone = sos.profilePhone ?? '';
    final address = sos.profileAddress ?? '';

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
                  imagePath: sos.profileImageLocalPath,
                  imageUrl: sos.profileImageUrl,
                  imageAsset: MyAssets.interestProfileCircle,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                name.isNotEmpty ? name : 'Unknown Profile',
                style: AppStyles.body(),
              ),
              const SizedBox(height: 20),
              if (email.isNotEmpty)
                _detailRow(Icons.email_outlined, 'Email', email),
              if (phone.isNotEmpty)
                _detailRow(Icons.phone_outlined, 'Phone', phone),
              if (address.isNotEmpty)
                _detailRow(Icons.location_on_outlined, 'Address', address),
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

  void _showSosSummaryDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => Dialog(
        backgroundColor: MyAppColors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.8,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 16, 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'SOS Alert Details',
                      style: AppStyles.body().copyWith(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, size: 20),
                      onPressed: () => Navigator.pop(ctx),
                      padding: EdgeInsets.zero,
                      constraints: BoxConstraints(),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),

              // Scrollable Content
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Location Section
                      Row(
                        children: [
                          Icon(
                            Icons.location_on_outlined,
                            size: 18,
                            color: MyAppColors.textGrey,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Location',
                            style: AppStyles.body2().copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Latitude',
                                        style: AppStyles.body3(
                                          color: MyAppColors.textGrey,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        sos.locationLat.toStringAsFixed(6),
                                        style: AppStyles.body3().copyWith(
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Longitude',
                                        style: AppStyles.body3(
                                          color: MyAppColors.textGrey,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        sos.locationLng.toStringAsFixed(6),
                                        style: AppStyles.body3().copyWith(
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            if (sos.locationAddress?.isNotEmpty == true) ...[
                              const SizedBox(height: 12),
                              Text(
                                'Address',
                                style: AppStyles.body3(
                                  color: MyAppColors.textGrey,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                sos.locationAddress!,
                                style: AppStyles.body3().copyWith(
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Recipients Section
                      Row(
                        children: [
                          Icon(
                            Icons.people_outline,
                            size: 18,
                            color: MyAppColors.textGrey,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Recipients (${sos.recipients.length})',
                            style: AppStyles.body2().copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      if (sos.recipients.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 20),
                          child: Center(
                            child: Text(
                              'No recipients',
                              style: AppStyles.body3(
                                color: MyAppColors.textGrey,
                              ),
                            ),
                          ),
                        )
                      else
                        ...sos.recipients.asMap().entries.map((entry) {
                          final recipient = entry.value;
                          return _buildRecipientCardRedesigned(
                            recipient,
                            context,
                          );
                        }).toList(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecipientCardRedesigned(
    SosRecipientModel recipient,
    BuildContext context,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F3FF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFD4C5F9)),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          leading: CircleAvatar(
            radius: 20,
            backgroundColor: const Color(0xFFD4C5F9),
            child: Text(
              recipient.name.isNotEmpty ? recipient.name[0].toUpperCase() : '?',
              style: TextStyle(
                color: const Color(0xFF6B4FBB),
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),
          ),
          title: Text(
            recipient.name,
            style: AppStyles.body2().copyWith(fontWeight: FontWeight.w600),
          ),
          subtitle: Text(
            '+${recipient.phone}',
            style: AppStyles.body3(color: MyAppColors.textGrey),
          ),
          trailing: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF8B7FD4),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'SMS',
                  style: AppStyles.body3(
                    color: Colors.white,
                  ).copyWith(fontSize: 11, fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(height: 4),
              Icon(
                Icons.keyboard_arrow_down,
                color: MyAppColors.textGrey,
                size: 20,
              ),
            ],
          ),
          children: [
            // Message Sent Section
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.check_circle_outline,
                      size: 16,
                      color: MyAppColors.textGrey,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Message Sent',
                      style: AppStyles.body3(
                        color: MyAppColors.textGrey,
                      ).copyWith(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Emergency Alert Box
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.warning, color: Colors.red, size: 14),
                          const SizedBox(width: 4),
                          Text(
                            'EMERGENCY ALERT',
                            style: AppStyles.body3().copyWith(
                              color: Colors.red,
                              fontWeight: FontWeight.bold,
                              fontSize: 11,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(Icons.warning, color: Colors.red, size: 14),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        recipient.message.isNotEmpty
                            ? recipient.message
                            : 'No message',
                        style: AppStyles.body3(),
                        textAlign: TextAlign.left,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 8),

                // Copy Button
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: recipient.message));
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Message copied to clipboard'),
                          duration: Duration(seconds: 2),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                    icon: Icon(Icons.copy, size: 14),
                    label: Text('Copy Message'),
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFF8B7FD4),
                      textStyle: AppStyles.body3(),
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
