// lib/features/safety_module/presentation/widgets/user_profile_status_card.dart

import 'package:flutter/material.dart';

import '../../../../app/themes/text_styles.dart';
import '../../../../app/themes/colors.dart';
import '../../../../shared/widgets/card_widget.dart';

class UserProfileStatusCard extends StatelessWidget {
  final bool isComplete;
  final String? userName;
  final String? userEmail;
  final String? userPhone;
  final VoidCallback onTapEdit;

  const UserProfileStatusCard({
    super.key,
    required this.isComplete,
    this.userName,
    this.userEmail,
    this.userPhone,
    required this.onTapEdit,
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
                  color: isComplete
                      ? MyAppColors.green.withValues(alpha: 0.1)
                      : MyAppColors.red.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  isComplete ? Icons.check_circle : Icons.error_outline,
                  color: isComplete ? MyAppColors.green : MyAppColors.red,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'User Profile',
                  style: AppStyles.body(fontWeight: FontWeight.w600),
                ),
              ),
              IconButton(
                onPressed: onTapEdit,
                icon: const Icon(Icons.edit, color: MyAppColors.primary),
                tooltip: 'Edit Profile',
              ),
            ],
          ),
          if (isComplete) ...[
            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 12),
            if (userName != null) _buildDetail(Icons.person, 'Name', userName!),
            if (userEmail != null && userEmail!.isNotEmpty) ...[
              const SizedBox(height: 8),
              _buildDetail(Icons.email, 'Email', userEmail!),
            ],
            if (userPhone != null && userPhone!.isNotEmpty) ...[
              const SizedBox(height: 8),
              _buildDetail(Icons.phone, 'Phone', userPhone!),
            ],
          ] else ...[
            const SizedBox(height: 8),
            Text(
              'Profile incomplete. Please add your name.',
              style: AppStyles.body4(color: MyAppColors.red),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDetail(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 16, color: MyAppColors.grey),
        const SizedBox(width: 8),
        Expanded(
          child: RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: '$label: ',
                  style: AppStyles.body4(
                    color: MyAppColors.grey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                TextSpan(
                  text: value,
                  style: AppStyles.body4(color: MyAppColors.textPrimary),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
