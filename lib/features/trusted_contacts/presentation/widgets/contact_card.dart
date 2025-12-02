// lib/features/trusted_contacts/presentation/widgets/contact_card.dart

import 'package:flutter/material.dart';

import '../../../../app/themes/app_styles.dart';
import '../../../../app/themes/colors.dart';
import '../../../../core/constants/assets.dart';
import '../../../../core/constants/strings.dart';
import '../../../../shared/widgets/card_widget.dart';
import '../../../../shared/widgets/edit_delete_bn.dart';
import '../../../../shared/widgets/spaces.dart';
import '../../domain/entities/trusted_contact_entity.dart';

class ContactCard extends StatelessWidget {
  final TrustedContactEntity contact;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const ContactCard({
    super.key,
    required this.contact,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: CardWidget(
        padding: 10,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              SpaceH10(),
              _buildStatusRow(),
              const SizedBox(height: 10),
              _buildSharingFlags(),
              const SizedBox(height: 12),
              _buildSOSMessage(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(contact.name, style: AppStyles.body(), maxLines: 1),
              const SizedBox(height: 4),
              Row(
                children: [
                  Image.asset(MyAssets.call, scale: 1.1),
                  const SizedBox(width: 6),
                  Text(
                    contact.phone,
                    style: AppStyles.body3(color: MyAppColors.textGrey),
                  ),
                ],
              ),
            ],
          ),
        ),
        EditDeleteBn(onTap: onEdit, isDelete: false),
        SpaceW10(),
        EditDeleteBn(onTap: onDelete, isDelete: true),
      ],
    );
  }

  Widget _buildStatusRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _SyncStatusPill(isSynced: contact.isSynced),
        Row(
          children: [
            if (contact.shareable)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: MyAppColors.blue.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(
                  Icons.share_outlined,
                  size: 12,
                  color: MyAppColors.blue,
                ),
              ),
            _ChannelIcons(contactType: contact.contactType),
          ],
        ),
      ],
    );
  }

  Widget _buildSharingFlags() {
    return Row(
      children: [
        _SharingFlag(
          label: 'Live location',
          isEnabled: contact.shareLiveLocation,
        ),
        const SizedBox(width: 8),
        _SharingFlag(
          label: 'Interest profile',
          isEnabled: contact.shareInterestProfile,
        ),
      ],
    );
  }

  Widget _buildSOSMessage() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: MyAppColors.red.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: MyAppColors.red.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.warning_amber_rounded,
                size: 16,
                color: MyAppColors.red,
              ),
              const SizedBox(width: 6),
              Text(
                'SOS Message',
                style: AppStyles.body3(
                  color: MyAppColors.red,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            contact.sosMessage,
            style: AppStyles.body4(color: MyAppColors.textPrimary),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _SyncStatusPill extends StatelessWidget {
  final bool isSynced;

  const _SyncStatusPill({required this.isSynced});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
      decoration: BoxDecoration(
        color: isSynced
            ? MyAppColors.green.withValues(alpha: 0.2)
            : MyAppColors.themeGrey.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(55),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isSynced ? Icons.cloud_done : Icons.cloud_off,
            size: 14,
            color: isSynced ? MyAppColors.green : MyAppColors.themeBlack,
          ),
          const SizedBox(width: 4),
          Text(
            isSynced ? Strings.onLine : Strings.offLine,
            style: AppStyles.body4(
              color: isSynced ? MyAppColors.green : MyAppColors.themeBlack,
            ),
          ),
        ],
      ),
    );
  }
}

class _ChannelIcons extends StatelessWidget {
  final ContactType contactType;

  const _ChannelIcons({required this.contactType});

  @override
  Widget build(BuildContext context) {
    final showSms =
        contactType == ContactType.sms || contactType == ContactType.both;
    final showWhatsApp =
        contactType == ContactType.whatsapp || contactType == ContactType.both;

    return Row(
      children: [
        if (showSms) _ChannelIcon(isSms: true),
        if (showWhatsApp) _ChannelIcon(isSms: false),
      ],
    );
  }
}

class _ChannelIcon extends StatelessWidget {
  final bool isSms;

  const _ChannelIcon({required this.isSms});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(55),
        color: isSms
            ? MyAppColors.blue.withValues(alpha: 0.2)
            : MyAppColors.green.withValues(alpha: 0.2),
      ),
      child: Row(
        children: [
          Image.asset(isSms ? MyAssets.message : MyAssets.whatsApp),
          SpaceW4(),
          Text(
            isSms ? Strings.sMS : Strings.whatsApp,
            style: AppStyles.body4(
              color: isSms ? MyAppColors.blue : MyAppColors.green,
            ),
          ),
        ],
      ),
    );
  }
}

class _SharingFlag extends StatelessWidget {
  final String label;
  final bool isEnabled;

  const _SharingFlag({required this.label, required this.isEnabled});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      decoration: BoxDecoration(
        color: MyAppColors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: MyAppColors.themeBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(
            MyAssets.dot,
            color: isEnabled ? MyAppColors.primary : MyAppColors.themeGrey,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: AppStyles.body4(
              color: isEnabled ? MyAppColors.textPrimary : MyAppColors.textGrey,
            ),
          ),
        ],
      ),
    );
  }
}
