// lib/features/wake_words/presentation/widgets/profile_picker_widget.dart

import 'package:flutter/material.dart';

import '../../../../app/themes/app_styles.dart';
import '../../../../app/themes/colors.dart';
import '../../../../features/interest_profiles/domain/entities/interest_profile_entity.dart';
import '../../../../shared/widgets/app_drop_down.dart';
import '../../../../shared/widgets/card_widget.dart';

class ProfilePickerWidget extends StatelessWidget {
  final List<InterestProfileEntity> profiles;
  final String? selectedId;
  final ValueChanged<String?>? onChanged;
  final bool loading;
  final bool enabled;

  const ProfilePickerWidget({
    super.key,
    required this.profiles,
    required this.selectedId,
    required this.onChanged,
    required this.loading,
    required this.enabled,
  });

  @override
  Widget build(BuildContext context) {
    final dd = AppDropdownButton<String>(
      label: '',
      showLabel: false,
      value:
          (selectedId != null && profiles.any((p) => p.profileId == selectedId))
          ? selectedId
          : null,
      items: profiles
          .map(
            (p) => DropdownMenuItem(
              value: p.profileId,
              child: Text(p.name, overflow: TextOverflow.ellipsis),
            ),
          )
          .toList(),
      onChanged: onChanged,
      prefixIcon: const Icon(Icons.person_outline, color: MyAppColors.primary),
      isRequired: true,
      validator: (value) {
        if (value == null) return 'Please select a profile';
        return null;
      },
    );

    return CardWidget(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('Interest Profile', style: AppStyles.body()),
              ),
              if (!enabled)
                const Icon(Icons.lock, size: 16, color: Colors.black45),
            ],
          ),
          const SizedBox(height: 12),
          if (loading)
            const LinearProgressIndicator(
              minHeight: 2,
              color: MyAppColors.primary,
            )
          else
            AbsorbPointer(
              absorbing: !enabled,
              child: Opacity(opacity: enabled ? 1 : 0.6, child: dd),
            ),
        ],
      ),
    );
  }
}
