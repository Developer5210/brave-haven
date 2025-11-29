// lib/features/wake_words/presentation/widgets/evidence_and_sos/sos_card.dart

import 'package:app/shared/widgets/show_image.dart';
import 'package:flutter/material.dart';

import '../../../../../app/themes/app_styles.dart';
import '../../../../../app/themes/colors.dart';
import '../../../../../shared/widgets/card_widget.dart';
import '../../../../../shared/widgets/spaces.dart';
import '../../../../core/constants/assets.dart';
import '../../domain/entities/sos_entity.dart';
import 'date_icon.dart';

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
                // Recipients
                Row(
                  children: [
                    const Icon(
                      Icons.people_outline,
                      size: 14,
                      color: MyAppColors.themeGrey,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Sent to ${sos.sentTo.length} contact${sos.sentTo.length != 1 ? 's' : ''}',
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
      barrierDismissible: false,
      builder: (ctx) => Dialog(
        backgroundColor: MyAppColors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Align(
                alignment: Alignment.topRight,
                child: GestureDetector(
                  child: const Icon(Icons.close, color: MyAppColors.red),
                  onTap: () => Navigator.pop(ctx),
                ),
              ),
              Row(
                children: [
                  const Icon(Icons.chat_bubble_outline, size: 20),
                  const SizedBox(width: 8),
                  Text('SOS Message', style: AppStyles.body()),
                ],
              ),
              const SizedBox(height: 12),
              Text(sos.message, style: AppStyles.body3()),
              const Divider(height: 32, color: MyAppColors.lightGrey),
              Row(
                children: [
                  const Icon(Icons.location_on_outlined, size: 20),
                  const SizedBox(width: 8),
                  Text('Location', style: AppStyles.body()),
                ],
              ),
              const SizedBox(height: 8),
              _buildLocationRow('Latitude', sos.locationLat.toStringAsFixed(6)),
              _buildLocationRow(
                'Longitude',
                sos.locationLng.toStringAsFixed(6),
              ),
              SpaceH2(),
              if (sos.locationAddress?.isNotEmpty == true)
                Text(sos.locationAddress!, style: AppStyles.body3()),
              const Divider(height: 32, color: MyAppColors.lightGrey),
              Row(
                children: [
                  const Icon(Icons.people, size: 20),
                  const SizedBox(width: 8),
                  Text('Recipients', style: AppStyles.body()),
                ],
              ),
              const SizedBox(height: 12),
              if (sos.sentTo.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text('No recipients', style: AppStyles.body3()),
                )
              else
                ...sos.sentTo
                    .map((contactId) => _buildRecipientTile(contactId))
                    .toList(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLocationRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: AppStyles.body2(color: MyAppColors.textGrey),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: AppStyles.body2(),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecipientTile(String contactData) {
    // Parse the contact data which comes as a string representation
    String displayName = 'Unknown';
    String? displayPhone;

    try {
      // The contactData contains: name, phone, contactType
      // Extract name using regex or string parsing
      final nameMatch = RegExp(r'name:\s*([^,}]+)').firstMatch(contactData);
      final phoneMatch = RegExp(r'phone:\s*([^,}]+)').firstMatch(contactData);

      if (nameMatch != null) {
        displayName = nameMatch.group(1)?.trim() ?? 'Unknown';
      }

      if (phoneMatch != null) {
        displayPhone = phoneMatch.group(1)?.trim();
      }
    } catch (e) {
      // Fallback: just show the raw string
      displayName = contactData.length > 20
          ? '${contactData.substring(0, 20)}...'
          : contactData;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: Colors.purple.shade100,
            child: Text(
              displayName.isNotEmpty ? displayName[0].toUpperCase() : '?',
              style: TextStyle(
                color: Colors.purple.shade700,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(displayName, style: AppStyles.body()),
                if (displayPhone != null && displayPhone.isNotEmpty)
                  Text(displayPhone, style: AppStyles.body3()),
              ],
            ),
          ),
          Container(width: 3, height: 40, color: Colors.purple.shade300),
        ],
      ),
    );
  }
}
