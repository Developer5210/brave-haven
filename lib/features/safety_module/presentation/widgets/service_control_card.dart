// lib/features/safety_module/presentation/widgets/service_control_card.dart

import 'package:flutter/material.dart';

import '../../../../app/themes/app_styles.dart';
import '../../../../app/themes/colors.dart';
import '../../../../features/interest_profiles/domain/entities/interest_profile_entity.dart';
import '../../../../shared/widgets/app_drop_down.dart';
import '../../../../shared/widgets/card_widget.dart';
import '../../constants/safety_constants.dart';

class ServiceControlCard extends StatelessWidget {
  final List<InterestProfileEntity> profiles;
  final String? selectedProfileId;
  final int ttlMinutes;
  final ValueChanged<String?> onProfileChanged;
  final ValueChanged<int> onTTLChanged;

  const ServiceControlCard({
    super.key,
    required this.profiles,
    required this.selectedProfileId,
    required this.ttlMinutes,
    required this.onProfileChanged,
    required this.onTTLChanged,
  });

  @override
  Widget build(BuildContext context) {
    return CardWidget(
      padding: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: MyAppColors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.check_circle,
                  color: MyAppColors.green,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Ready to Start',
                  style: AppStyles.body(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1),
          const SizedBox(height: 16),

          // Interest Profile Dropdown
          Text('Select Interest Profile', style: AppStyles.body2()),
          const SizedBox(height: 8),
          AppDropdownButton<String>(
            label: '',
            showLabel: false,
            value: selectedProfileId,
            items: profiles
                .map(
                  (p) => DropdownMenuItem(
                    value: p.profileId,
                    child: Text(p.name, overflow: TextOverflow.ellipsis),
                  ),
                )
                .toList(),
            onChanged: onProfileChanged,
            prefixIcon: const Icon(
              Icons.person_outline,
              color: MyAppColors.primary,
            ),
            isRequired: true,
          ),

          const SizedBox(height: 20),

          // TTL Slider
          Text('Service Duration', style: AppStyles.body2()),
          const SizedBox(height: 8),
          _TTLSlider(value: ttlMinutes, onChanged: onTTLChanged),
        ],
      ),
    );
  }
}

class _TTLSlider extends StatelessWidget {
  final int value;
  final ValueChanged<int> onChanged;

  const _TTLSlider({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    // Find closest value in allowed list
    final allowedValues = SafetyConstants.allowedTTLMinutes;
    final currentIndex = allowedValues.indexOf(value);
    final sliderValue = currentIndex >= 0 ? currentIndex.toDouble() : 1.0;

    return Column(
      children: [
        // Display selected value
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: MyAppColors.lightPrimary.withOpacity(0.3),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.timer, color: MyAppColors.primary, size: 24),
              const SizedBox(width: 8),
              Text(
                SafetyConstants.ttlLabels[value] ?? '$value minutes',
                style: AppStyles.body(
                  fontWeight: FontWeight.w600,
                  color: MyAppColors.primary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),

        // Slider
        Slider(
          value: sliderValue,
          min: 0,
          max: (allowedValues.length - 1).toDouble(),
          divisions: allowedValues.length - 1,
          label: SafetyConstants.ttlLabels[value] ?? '$value min',
          onChanged: (newValue) {
            final index = newValue.round();
            if (index >= 0 && index < allowedValues.length) {
              onChanged(allowedValues[index]);
            }
          },
          activeColor: MyAppColors.primary,
          inactiveColor: MyAppColors.lightGrey,
        ),

        // Min/Max labels
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                SafetyConstants.ttlLabels[allowedValues.first] ?? '',
                style: AppStyles.body4(color: MyAppColors.grey),
              ),
              Text(
                SafetyConstants.ttlLabels[allowedValues.last] ?? '',
                style: AppStyles.body4(color: MyAppColors.grey),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
