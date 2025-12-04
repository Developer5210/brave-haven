import 'package:app/features/interest_profiles/domain/entities/interest_profile_entity.dart';
import 'package:flutter/material.dart';

import '../../../../app/themes/app_styles.dart';
import '../../../../app/themes/colors.dart';
import '../../../../core/constants/assets.dart';
import '../../../../shared/widgets/show_image.dart';
import '../../../../shared/widgets/spaces.dart';

class ServiceReadyContent extends StatelessWidget {
  final List<InterestProfileEntity> profiles;
  final String? selectedProfileId;
  final int ttlMinutes;
  final ValueChanged<String> onProfileChanged;
  final ValueChanged<int> onTTLChanged;
  final VoidCallback onStart;

  const ServiceReadyContent({
    super.key,
    required this.profiles,
    required this.selectedProfileId,
    required this.ttlMinutes,
    required this.onProfileChanged,
    required this.onTTLChanged,
    required this.onStart,
  });

  int _getTTLValue(int minutes) {
    if (minutes <= 30) return 0;
    if (minutes <= 60) return 1;
    if (minutes <= 1440) return 2;
    return 3;
  }

  int _getMinutesFromValue(int value) {
    switch (value) {
      case 0:
        return 30;
      case 1:
        return 60;
      case 2:
        return 1440;
      case 3:
        return 4320;
      default:
        return 60;
    }
  }

  @override
  Widget build(BuildContext context) {
    InterestProfileEntity? selectedProfile;
    try {
      selectedProfile = profiles.firstWhere(
        (p) => p.profileId == selectedProfileId,
      );
    } catch (e) {
      selectedProfile = profiles.isNotEmpty ? profiles.first : null;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Select Profile Header
        Text(
          'Select Profile',
          style: AppStyles.body3(
            color: MyAppColors.textGrey,
            fontWeight: FontWeight.w500,
          ),
        ),
        SpaceH12(),

        // Profile Selector
        GestureDetector(
          onTap: () => _showProfileSelector(context),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Row(
              children: [
                MyShowImage(
                  width: 40,
                  height: 40,
                  shape: BoxShape.circle,
                  imagePath: selectedProfile?.imageLocalPath,
                  imageUrl: selectedProfile?.imageUrl,
                  imageAsset: MyAssets.interestProfileCircle,
                  imageText: selectedProfile?.name,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    selectedProfile?.name ?? 'Select profile',
                    style: AppStyles.body2(fontWeight: FontWeight.w500),
                  ),
                ),
                Icon(Icons.keyboard_arrow_down, color: Colors.grey.shade600),
              ],
            ),
          ),
        ),
        SpaceH20(),

        // Duration Question
        Text(
          'How long should listening stay active?',
          style: AppStyles.body3(
            color: MyAppColors.textGrey,
            fontWeight: FontWeight.w500,
          ),
        ),
        SpaceH16(),

        // Duration Options
        Row(
          children: [
            _buildDurationOption('30 min', 0),
            _buildDurationOption('1 Hour', 1),
            _buildDurationOption('1 Day', 2),
            _buildDurationOption('3 Days', 3),
          ],
        ),
        SpaceH12(),

        // Slider
        SliderTheme(
          data: SliderThemeData(
            activeTrackColor: const Color(0xFF7C4DFF),
            inactiveTrackColor: Colors.grey.shade200,
            thumbColor: const Color(0xFF7C4DFF),
            overlayColor: const Color(0xFF7C4DFF).withOpacity(0.2),
            trackHeight: 4,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
          ),
          child: Slider(
            value: _getTTLValue(ttlMinutes).toDouble(),
            min: 0,
            max: 3,
            divisions: 3,
            onChanged: (val) {
              onTTLChanged(_getMinutesFromValue(val.toInt()));
            },
          ),
        ),
        SpaceH20(),

        // Start Service Button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: onStart,
            style: ElevatedButton.styleFrom(
              backgroundColor: MyAppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
            child: Text(
              'Start Service',
              style: AppStyles.body2(
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDurationOption(String label, int value) {
    final isSelected = _getTTLValue(ttlMinutes) == value;

    return Expanded(
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: AppStyles.body3(
          color: isSelected ? const Color(0xFF7C4DFF) : MyAppColors.textGrey,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
        ),
      ),
    );
  }

  void _showProfileSelector(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Select Profile',
              style: AppStyles.body(fontWeight: FontWeight.bold),
            ),
            SpaceH16(),
            ...profiles.map((profile) {
              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: MyShowImage(
                  width: 45,
                  height: 45,
                  shape: BoxShape.circle,
                  imagePath: profile.imageLocalPath,
                  imageUrl: profile.imageUrl,
                  imageAsset: MyAssets.interestProfileCircle,
                  imageText: profile.name,
                ),
                title: Text(
                  profile.name,
                  style: AppStyles.body2(fontWeight: FontWeight.w500),
                ),
                trailing: selectedProfileId == profile.profileId
                    ? const Icon(Icons.check_circle, color: MyAppColors.primary)
                    : null,
                onTap: () {
                  onProfileChanged(profile.profileId);
                  Navigator.pop(ctx);
                },
              );
            }).toList(),
          ],
        ),
      ),
    );
  }
}
