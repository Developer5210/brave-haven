// lib/features/trusted_contacts/presentation/widgets/text_input_field.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../app/themes/app_styles.dart';
import '../../../../app/themes/colors.dart';
import '../../../../shared/widgets/spaces.dart';

class TextInputField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final int? maxLength;
  final List<TextInputFormatter>? inputFormatters;

  const TextInputField({
    super.key,
    required this.controller,
    required this.label,
    required this.icon,
    this.validator,
    this.keyboardType,
    this.maxLength,
    this.inputFormatters,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 5),
            child: Row(
              children: [
                Text(
                  label,
                  style: AppStyles.body2(color: MyAppColors.themeGrey),
                ),
                SpaceW2(),
                Text('*', style: AppStyles.body3(color: MyAppColors.red)),
              ],
            ),
          ),
          SpaceH4(),
          TextFormField(
            controller: controller,
            validator: validator,
            keyboardType: keyboardType,
            maxLength: maxLength,
            inputFormatters: inputFormatters,
            decoration: InputDecoration(
              hintText: label,
              hintStyle: AppStyles.body2(color: MyAppColors.textLight),
              prefixIcon: Icon(icon, color: MyAppColors.themeGrey, size: 18),
              filled: true,
              fillColor: MyAppColors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(
                vertical: 16,
                horizontal: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
