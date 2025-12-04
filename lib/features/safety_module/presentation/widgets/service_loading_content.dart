import 'package:flutter/material.dart';

import '../../../../app/themes/colors.dart';

class ServiceLoadingContent extends StatelessWidget {
  const ServiceLoadingContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: 32,
          height: 32,
          child: CircularProgressIndicator(
            strokeWidth: 3,
            valueColor: AlwaysStoppedAnimation<Color>(
              MyAppColors.primary.withOpacity(0.7),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Loading Safety Service',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Please wait...',
          style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
        ),
      ],
    );
  }
}
