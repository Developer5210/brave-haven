// lib/features/wake_words/presentation/widgets/evidence_and_sos/sos_card.dart

import 'package:app/shared/widgets/show_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../../app/themes/app_styles.dart';
import '../../../../../app/themes/colors.dart';
import '../../../../../core/constants/assets.dart';
import '../../../../../shared/widgets/card_widget.dart';
import '../../../../../shared/widgets/date_icon.dart';
import '../../../../../shared/widgets/spaces.dart';
import '../../../data/models/sos_recipient_model.dart';
import '../../../domain/entities/sos_entity.dart';

class SosCard extends StatelessWidget {
  final SosEntity sos;
  final VoidCallback onDelete;

  const SosCard({super.key, required this.sos, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final profileId = sos.profileId;

    return CardWidget(
      padding: 10,
      margin: EdgeInsets.only(bottom: 12),
      child: Column(
        children: [
          ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
            leading: GestureDetector(
              onTap: () => _showProfileDetails(context),
              child: Stack(
                children: [
                  MyShowImage(
                    imagePath: sos.profileImageLocalPath,
                    imageUrl: sos.profileImageUrl,
                    imageAsset: MyAssets.interestProfileCircle,
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: sos.delivered ? Colors.green : Colors.orange,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: Icon(
                        sos.delivered ? Icons.check : Icons.schedule,
                        color: Colors.white,
                        size: 10,
                      ),
                    ),
                  ),
                ],
              ),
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
                        sos.profileName?.isNotEmpty == true
                            ? sos.profileName!
                            : 'Profile: $profileId',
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
                          color: Colors.red.shade50,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'SOS',
                          style: AppStyles.body3(color: MyAppColors.red),
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DateIcon(
                      isDate: true,
                      date: sos.lastModifiedAt.toIso8601String(),
                      isString: true,
                    ),
                    SpaceH4(),
                    DateIcon(
                      isDate: false,
                      date: sos.lastModifiedAt.toIso8601String(),
                      isString: true,
                    ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 5.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Wake Word
                if (sos.wakeWord.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.warning_rounded,
                        size: 14,
                        color: Colors.red.shade700,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        sos.wakeWord,
                        style: AppStyles.body3(color: MyAppColors.error),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 8),
                // Recipients Count
                Row(
                  children: [
                    const Icon(
                      Icons.people_outline,
                      size: 14,
                      color: MyAppColors.themeGrey,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Sent to ${sos.recipients.length} contact${sos.recipients.length != 1 ? 's' : ''}',
                      style: AppStyles.body3(),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                // Location
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 14,
                      color: MyAppColors.themeGrey,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        sos.locationAddress != null &&
                                sos.locationAddress!.isNotEmpty
                            ? sos.locationAddress!
                            : 'Lat: ${sos.locationLat.toStringAsFixed(4)}, Lng: ${sos.locationLng.toStringAsFixed(4)}',
                        style: AppStyles.body3(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          SpaceH20(),
          Align(
            alignment: Alignment.bottomLeft,
            child: _buildViewDetailsButton(context),
          ),
        ],
      ),
    );
  }

  Widget _buildViewDetailsButton(BuildContext context) {
    return SizedBox(
      height: 40,
      width: 150,
      child: OutlinedButton(
        onPressed: () => _showSosSummaryDialog(context),
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: MyAppColors.primary, width: 1),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          padding: EdgeInsets.zero,
        ),
        child: Text(
          'View Details',
          style: AppStyles.body3(
            color: MyAppColors.primary,
          ).copyWith(fontSize: 10, fontWeight: FontWeight.w500),
        ),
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
                padding: const EdgeInsets.fromLTRB(20, 16, 16, 8),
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
                      icon: const Icon(Icons.close, color: MyAppColors.red),
                      onPressed: () => Navigator.pop(ctx),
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
                      _buildSectionHeader(
                        Icons.location_on_outlined,
                        'Location',
                      ),
                      const SizedBox(height: 12),
                      _buildLocationInfo(),

                      const Divider(height: 32, color: MyAppColors.lightGrey),

                      // Recipients Section
                      _buildSectionHeader(
                        Icons.people,
                        'Recipients (${sos.recipients.length})',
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
                          final index = entry.key;
                          final recipient = entry.value;
                          return _buildRecipientCard(recipient, index, context);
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

  Widget _buildSectionHeader(IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, size: 22, color: MyAppColors.primary),
        const SizedBox(width: 8),
        Text(
          title,
          style: AppStyles.body().copyWith(
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
      ],
    );
  }

  Widget _buildLocationInfo() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Latitude',
                      style: AppStyles.body3(color: MyAppColors.textGrey),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      sos.locationLat.toStringAsFixed(6),
                      style: AppStyles.body2(),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Longitude',
                      style: AppStyles.body3(color: MyAppColors.textGrey),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      sos.locationLng.toStringAsFixed(6),
                      style: AppStyles.body2(),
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
              style: AppStyles.body3(color: MyAppColors.textGrey),
            ),
            const SizedBox(height: 4),
            Text(sos.locationAddress!, style: AppStyles.body2()),
          ],
        ],
      ),
    );
  }

  Widget _buildRecipientCard(
    SosRecipientModel recipient,
    int index,
    BuildContext context,
  ) {
    final colors = [
      Colors.purple,
      Colors.blue,
      Colors.green,
      Colors.orange,
      Colors.pink,
    ];
    final color = colors[index % colors.length];

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.shade200, width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Recipient Header
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.shade50,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(10),
                topRight: Radius.circular(10),
              ),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: color.shade100,
                  child: Text(
                    recipient.name.isNotEmpty
                        ? recipient.name[0].toUpperCase()
                        : '?',
                    style: TextStyle(
                      color: color.shade700,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        recipient.name,
                        style: AppStyles.body().copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Icon(
                            Icons.phone_outlined,
                            size: 12,
                            color: MyAppColors.textGrey,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              recipient.phone,
                              style: AppStyles.body3(),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: color.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    recipient.contactType.toUpperCase(),
                    style: AppStyles.body3(
                      color: color.shade700,
                    ).copyWith(fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),

          // Message Content
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.message_outlined,
                      size: 16,
                      color: color.shade700,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Message Sent',
                      style: AppStyles.body3(
                        color: color.shade700,
                      ).copyWith(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Text(
                    recipient.message.isNotEmpty
                        ? recipient.message
                        : 'No message',
                    style: AppStyles.body3(),
                  ),
                ),

                // Copy Button
                const SizedBox(height: 8),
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
                      foregroundColor: color.shade700,
                      textStyle: AppStyles.body3(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
