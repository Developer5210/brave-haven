// lib/features/trusted_contacts/presentation/widgets/empty_contacts_view.dart

import 'package:flutter/material.dart';

import '../../../../app/themes/colors.dart';

class EmptyContactsView extends StatelessWidget {
  final VoidCallback onAddContact;

  const EmptyContactsView({super.key, required this.onAddContact});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.verified_user_outlined,
              size: 64,
              color: MyAppColors.themeGrey,
            ),
            const SizedBox(height: 12),
            const Text(
              'No trusted contacts',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            const Text(
              'Add someone you trust to receive alerts.',
              textAlign: TextAlign.center,
              style: TextStyle(color: MyAppColors.themeGrey),
            ),
          ],
        ),
      ),
    );
  }
}
