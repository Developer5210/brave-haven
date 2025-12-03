import 'package:flutter/material.dart';

import '../../../../app/themes/app_styles.dart';
import '../../../../app/themes/colors.dart';
import '../../../../shared/widgets/spaces.dart';

class ServiceReadyCard extends StatelessWidget {
  final List<dynamic> profiles;
  final String? selectedProfileId;
  final int ttlMinutes;
  final Function(String) onProfileChanged;
  final Function(int) onTTLChanged;
  final VoidCallback onStart;

  const ServiceReadyCard({
    super.key,
    required this.profiles,
    required this.selectedProfileId,
    required this.ttlMinutes,
    required this.onProfileChanged,
    required this.onTTLChanged,
    required this.onStart,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 185,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF4ECDC4), Color(0xFF44A08D)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: MyAppColors.lightGrey),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Service Ready',
            style: AppStyles.body(
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          SpaceH8(),
          // Profile Dropdown
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(8),
            ),
            child: DropdownButton<String>(
              value: selectedProfileId,
              isExpanded: true,
              underline: const SizedBox(),
              dropdownColor: const Color(0xFF44A08D),
              style: AppStyles.body3(color: Colors.white),
              items: profiles.map((profile) {
                return DropdownMenuItem<String>(
                  value: profile.profileId,
                  child: Text(
                    profile.name,
                    style: AppStyles.body3(color: Colors.white),
                  ),
                );
              }).toList(),
              onChanged: (val) {
                if (val != null) onProfileChanged(val);
              },
            ),
          ),
          SpaceH5(),
          // TTL Slider
          Row(
            children: [
              Text(
                'TTL: ${ttlMinutes}m',
                style: AppStyles.body3(color: Colors.white),
              ),
              Expanded(
                child: Slider(
                  value: ttlMinutes.toDouble(),
                  min: 5,
                  max: 120,
                  divisions: 23,
                  activeColor: Colors.white,
                  inactiveColor: Colors.white.withValues(alpha: 0.3),
                  onChanged: (val) => onTTLChanged(val.toInt()),
                ),
              ),
            ],
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onStart,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF44A08D),
                padding: const EdgeInsets.symmetric(vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                'Start Service',
                style: AppStyles.body3(fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
