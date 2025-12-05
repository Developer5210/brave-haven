// lib/shared/widgets/app_dropdown_button.dart
import 'package:flutter/material.dart';

import '../../app/themes/text_styles.dart';
import '../../app/themes/colors.dart';
import 'spaces.dart';

class AppDropdownButton<T> extends StatelessWidget {
  final String label;
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;
  final FormFieldValidator<T>? validator;
  final Widget? prefixIcon;
  final bool isRequired;
  final bool? showLabel;

  const AppDropdownButton({
    super.key,
    required this.label,
    this.value,
    required this.items,
    this.onChanged,
    this.validator,
    this.prefixIcon,
    this.isRequired = false,
    this.showLabel = true,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ----- label + asterisk -----
          if (showLabel == true)
            Padding(
              padding: const EdgeInsets.only(left: 5),
              child: Row(
                children: [
                  Text(
                    label,
                    style: AppStyles.body2(color: MyAppColors.themeGrey),
                  ),
                  if (isRequired) ...[
                    SpaceW2(),
                    Text('*', style: AppStyles.body3(color: MyAppColors.red)),
                  ],
                ],
              ),
            ),
          if (showLabel == true) SpaceH4(),

          // ----- dropdown -----
          DropdownButtonFormField<T>(
            value: value,
            items: items,
            onChanged: onChanged,
            validator: validator,
            decoration: InputDecoration(
              hintText: label,
              hintStyle: AppStyles.body2(color: MyAppColors.textGrey),
              prefixIcon: prefixIcon,
              filled: true,
              fillColor: const Color(0xFFF9FAFB),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: MyAppColors.primary.withOpacity(0.5),
                  width: 1.5,
                ),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: MyAppColors.red.withOpacity(0.5),
                  width: 1.5,
                ),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: MyAppColors.red, width: 1.5),
              ),
              contentPadding: const EdgeInsets.symmetric(
                vertical: 16,
                horizontal: 12,
              ),
            ),
            icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 24),
            style: AppStyles.body2(color: MyAppColors.textPrimary),
            dropdownColor: const Color(0xFFF9FAFB),
            isExpanded: true,
            menuMaxHeight: 250,
            borderRadius: BorderRadius.circular(12),
          ),
        ],
      ),
    );
  }
}
