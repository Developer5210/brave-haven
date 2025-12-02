import 'package:flutter/material.dart';

import '../../../../app/themes/app_styles.dart';
import '../../../../app/themes/colors.dart';
import '../../../../shared/widgets/card_widget.dart';
import '../../../profile/domain/entities/profile_entity.dart';

class UserStatusWidget extends StatelessWidget {
  final MyUserEntity? user;

  const UserStatusWidget({super.key, this.user});

  @override
  Widget build(BuildContext context) {
    final hasUser = user != null && user!.name.isNotEmpty;

    return CardWidget(
      padding: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                hasUser ? Icons.check_circle : Icons.error_outline,
                color: hasUser ? MyAppColors.green : MyAppColors.red,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'User Profile',
                  style: AppStyles.body(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          if (hasUser) ...[
            const SizedBox(height: 12),
            _buildUserDetail(Icons.person, 'Name', user!.name),
            if (user!.email.isNotEmpty) ...[
              const SizedBox(height: 8),
              _buildUserDetail(Icons.email, 'Email', user!.email),
            ],
            if (user!.phoneNumber != null && user!.phoneNumber!.isNotEmpty) ...[
              const SizedBox(height: 8),
              _buildUserDetail(Icons.phone, 'Phone', user!.phoneNumber!),
            ],
          ] else ...[
            const SizedBox(height: 8),
            Text(
              'No user profile found. Please set up your profile first.',
              style: AppStyles.body4(color: MyAppColors.red),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildUserDetail(IconData icon, String label, String value) {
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
