// lib/features/ai_module/presentation/widgets/partner_detail/sos_card_redesigned.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../../app/themes/app_colors.dart';
import '../../../../../app/themes/app_decorations.dart';
import '../../../../../app/themes/app_spacings.dart';
import '../../../../../app/themes/app_text_styles.dart';
import '../../../../../core/utils/time_formatter.dart';
import '../../../../../shared/widgets/app_avatar.dart';
import '../../../../../shared/widgets/app_badge.dart';
import '../../../../../shared/widgets/app_buttons.dart';
import '../../../../../shared/widgets/app_snackbar.dart';
import '../../../data/models/sos_recipient_model.dart';
import '../../../domain/entities/sos_entity.dart';

class SosCard extends StatelessWidget {
  final SosEntity sos;
  final VoidCallback onDelete;

  const SosCard({Key? key, required this.sos, required this.onDelete})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    final name = sos.profileName ?? '';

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
          AppAvatar(
            name: name.isNotEmpty ? name : 'Unknown',
            imageUrl: sos.profileImageUrl,
            imagePath: sos.profileImageLocalPath,
            size: 56,
            backgroundColor: AppColors.primaryLight,
            onTap: () => _showProfileDialog(context),
            badge: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.warning,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: const Icon(
                Icons.warning_rounded,
                color: Colors.white,
                size: 12,
              ),
            ),
          ),
          const SizedBox(width: AppSpacings.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(context, name),
                const SizedBox(height: AppSpacings.lg),
                if (sos.wakeWord.isNotEmpty) _buildWakeWord(),
                const SizedBox(height: AppSpacings.sm),
                _buildRecipientCount(),
                const SizedBox(height: AppSpacings.sm),
                _buildLocation(),
                const SizedBox(height: AppSpacings.xl),
                AppButtons.custom(
                  height: 48,
                  isOutlined: true,
                  text: 'View Details',
                  onPressed: () => _showDetailsDialog(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, String name) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name.isNotEmpty ? name : 'Profile: ${sos.profileId}',
                style: AppTextStyles.h4,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: AppSpacings.xs),
              const AppBadge(text: 'SOS', type: BadgeType.sos),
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
                  TimeFormatter.formatDate(sos.lastModifiedAt),
                  style: AppTextStyles.caption,
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              TimeFormatter.formatTime(sos.lastModifiedAt),
              style: AppTextStyles.caption,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildWakeWord() {
    return Row(
      children: [
        Icon(Icons.warning_rounded, size: 16, color: AppColors.error),
        const SizedBox(width: AppSpacings.xs),
        Text(
          sos.wakeWord,
          style: AppTextStyles.label.copyWith(
            color: AppColors.error,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildRecipientCount() {
    return Row(
      children: [
        Icon(Icons.people_outline, size: 16, color: AppColors.textSecondary),
        const SizedBox(width: AppSpacings.xs),
        Text(
          'Sent to ${sos.recipients.length} contact${sos.recipients.length != 1 ? 's' : ''}',
          style: AppTextStyles.bodySmall,
        ),
      ],
    );
  }

  Widget _buildLocation() {
    final displayText = sos.locationAddress?.isNotEmpty == true
        ? sos.locationAddress!
        : 'Lat: ${sos.locationLat.toStringAsFixed(4)}, Lng: ${sos.locationLng.toStringAsFixed(4)}';

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          Icons.location_on_outlined,
          size: 16,
          color: AppColors.textSecondary,
        ),
        const SizedBox(width: AppSpacings.xs),
        Expanded(
          child: Text(
            displayText,
            style: AppTextStyles.bodySmall,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  void _showProfileDialog(BuildContext context) {
    final name = sos.profileName ?? '';
    final email = sos.profileEmail ?? '';
    final phone = sos.profilePhone ?? '';
    final address = sos.profileAddress ?? '';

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
                imageUrl: sos.profileImageUrl,
                imagePath: sos.profileImageLocalPath,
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

  void _showDetailsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: AppDecorations.radiusXLarge,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.8,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDialogHeader(ctx),
              const Divider(height: 1),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacings.xl),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLocationSection(),
                      const SizedBox(height: AppSpacings.xxl),
                      _buildRecipientsSection(context),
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

  Widget _buildDialogHeader(BuildContext ctx) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacings.xl,
        AppSpacings.lg,
        AppSpacings.lg,
        AppSpacings.lg,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('SOS Alert Details', style: AppTextStyles.h3),
          IconButton(
            icon: const Icon(Icons.close, size: 20),
            onPressed: () => Navigator.pop(ctx),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.location_on_outlined,
              size: 18,
              color: AppColors.textSecondary,
            ),
            const SizedBox(width: AppSpacings.sm),
            Text('Location', style: AppTextStyles.labelBold),
          ],
        ),
        const SizedBox(height: AppSpacings.md),
        Container(
          padding: const EdgeInsets.all(AppSpacings.lg),
          decoration: BoxDecoration(
            color: AppColors.infoLight,
            borderRadius: AppDecorations.radiusMedium,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: _buildCoordinate(
                      'Latitude',
                      sos.locationLat.toStringAsFixed(6),
                    ),
                  ),
                  const SizedBox(width: AppSpacings.lg),
                  Expanded(
                    child: _buildCoordinate(
                      'Longitude',
                      sos.locationLng.toStringAsFixed(6),
                    ),
                  ),
                ],
              ),
              if (sos.locationAddress?.isNotEmpty == true) ...[
                const SizedBox(height: AppSpacings.md),
                Text('Address', style: AppTextStyles.caption),
                const SizedBox(height: 4),
                Text(
                  sos.locationAddress!,
                  style: AppTextStyles.bodySmall.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCoordinate(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.caption),
        const SizedBox(height: 4),
        Text(
          value,
          style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.w500),
        ),
      ],
    );
  }

  Widget _buildRecipientsSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.people_outline,
              size: 18,
              color: AppColors.textSecondary,
            ),
            const SizedBox(width: AppSpacings.sm),
            Text(
              'Recipients (${sos.recipients.length})',
              style: AppTextStyles.labelBold,
            ),
          ],
        ),
        const SizedBox(height: AppSpacings.lg),
        if (sos.recipients.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacings.xl),
              child: Text(
                'No recipients',
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textTertiary,
                ),
              ),
            ),
          )
        else
          ...sos.recipients
              .map((r) => _buildRecipientCard(r, context))
              .toList(),
      ],
    );
  }

  Widget _buildRecipientCard(
    SosRecipientModel recipient,
    BuildContext context,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacings.md),
      decoration: BoxDecoration(
        color: AppColors.purpleCardBg,
        borderRadius: AppDecorations.radiusMedium,
        border: Border.all(color: AppColors.primaryLight),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(
            horizontal: AppSpacings.lg,
            vertical: AppSpacings.sm,
          ),
          childrenPadding: const EdgeInsets.fromLTRB(
            AppSpacings.lg,
            0,
            AppSpacings.lg,
            AppSpacings.lg,
          ),
          leading: CircleAvatar(
            radius: 20,
            backgroundColor: AppColors.primaryLight,
            child: Text(
              recipient.name.isNotEmpty ? recipient.name[0].toUpperCase() : '?',
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),
          ),
          title: Text(
            recipient.name,
            style: AppTextStyles.bodyMedium.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          subtitle: Text('+${recipient.phone}', style: AppTextStyles.caption),
          trailing: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacings.sm + 2,
                  vertical: AppSpacings.xs,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'SMS',
                  style: AppTextStyles.caption.copyWith(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Icon(
                Icons.keyboard_arrow_down,
                color: AppColors.textSecondary,
                size: 20,
              ),
            ],
          ),
          children: [_buildMessageContent(recipient, context)],
        ),
      ),
    );
  }

  Widget _buildMessageContent(
    SosRecipientModel recipient,
    BuildContext context,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.check_circle_outline,
              size: 16,
              color: AppColors.textSecondary,
            ),
            const SizedBox(width: AppSpacings.xs),
            Text(
              'Message Sent',
              style: AppTextStyles.caption.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacings.sm),
        Container(
          padding: const EdgeInsets.all(AppSpacings.md),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: AppDecorations.radiusSmall,
            border: Border.all(color: AppColors.borderLight),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.warning, color: AppColors.error, size: 14),
                  const SizedBox(width: 4),
                  Text(
                    'EMERGENCY ALERT',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.error,
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(Icons.warning, color: AppColors.error, size: 14),
                ],
              ),
              const SizedBox(height: AppSpacings.sm),
              Text(
                recipient.message.isNotEmpty ? recipient.message : 'No message',
                style: AppTextStyles.bodySmall,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacings.sm),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: recipient.message));
              AppSnackbar.success(context, 'Message copied to clipboard');
            },
            icon: const Icon(Icons.copy, size: 14),
            label: const Text('Copy Message'),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.primary,
              textStyle: AppTextStyles.caption,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacings.sm,
                vertical: AppSpacings.xs,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
