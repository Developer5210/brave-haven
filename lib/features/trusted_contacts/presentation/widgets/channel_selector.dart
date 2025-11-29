// lib/features/trusted_contacts/presentation/widgets/channel_selector.dart

import 'package:flutter/material.dart';

import '../../../../app/themes/app_styles.dart';
import '../../../../app/themes/colors.dart';
import '../../../../core/constants/assets.dart';
import '../../../../shared/widgets/card_widget.dart';
import '../../../../shared/widgets/spaces.dart';
import '../../domain/entities/trusted_contact_entity.dart';

class ChannelSelector extends StatelessWidget {
  final ContactType selectedChannel;
  final ValueChanged<ContactType> onChannelChanged;

  const ChannelSelector({
    super.key,
    required this.selectedChannel,
    required this.onChannelChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Channel', style: AppStyles.body()),
        SpaceH4(),
        CardWidget(
          padding: 10,
          child: Wrap(
            spacing: 8,
            children: [
              _ChannelChip(
                type: ContactType.sms,
                label: 'SMS',
                icon: MyAssets.message,
                isSelected: selectedChannel == ContactType.sms,
                onTap: () => onChannelChanged(ContactType.sms),
              ),
              _ChannelChip(
                type: ContactType.whatsapp,
                label: 'WhatsApp',
                icon: MyAssets.whatsApp,
                isSelected: selectedChannel == ContactType.whatsapp,
                onTap: () => onChannelChanged(ContactType.whatsapp),
              ),
              _ChannelChip(
                type: ContactType.both,
                label: 'Both',
                icon: MyAssets.both,
                isSelected: selectedChannel == ContactType.both,
                onTap: () => onChannelChanged(ContactType.both),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ChannelChip extends StatelessWidget {
  final ContactType type;
  final String label;
  final String icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _ChannelChip({
    required this.type,
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      selected: isSelected,
      onSelected: (_) => onTap(),
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(
            icon,
            color: isSelected ? MyAppColors.white : MyAppColors.themeBlack,
          ),
          SpaceW4(),
          Text(label),
          SpaceW4(),
          Image.asset(MyAssets.check, color: MyAppColors.white),
        ],
      ),
      selectedColor: MyAppColors.green,
      labelStyle: AppStyles.body3(
        color: isSelected ? MyAppColors.white : MyAppColors.themeBlack,
      ),
      disabledColor: MyAppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadiusGeometry.circular(10),
      ),
      showCheckmark: false,
      backgroundColor: MyAppColors.white,
      side: const BorderSide(color: MyAppColors.themeBorder),
    );
  }
}
