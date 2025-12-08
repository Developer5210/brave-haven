import 'package:app/app/themes/app_colors.dart';
import 'package:app/app/themes/app_decorations.dart';
import 'package:app/app/themes/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/themes/app_spacings.dart';

abstract class AppTextFields {
  static Widget name({required TextEditingController controller}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 5),
            child: Row(
              children: [
                Text('Full Name', style: AppTextStyles.label),
                SizedBox(width: AppSpacings.xxs),
                Text(
                  '*',
                  style: AppTextStyles.label.copyWith(color: AppColors.error),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          TextFormField(
            controller: controller,
            validator: _validateName,
            keyboardType: TextInputType.name,
            maxLength: 50,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^[a-zA-Z\s]*$')),
            ],
            decoration: AppDecorations.inputDecoration(hintText: 'Full Name'),
          ),
        ],
      ),
    );
  }

  static Widget email({required TextEditingController controller}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 5),
            child: Row(
              children: [
                Text('Email', style: AppTextStyles.label),
                SizedBox(width: AppSpacings.xxs),
                Text(
                  '*',
                  style: AppTextStyles.label.copyWith(color: AppColors.error),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          TextFormField(
            controller: controller,
            validator: _validateEmail,
            keyboardType: TextInputType.emailAddress,
            maxLength: 100,
            decoration: AppDecorations.inputDecoration(hintText: 'Email'),
          ),
        ],
      ),
    );
  }

  static Widget phone({
    required TextEditingController controller,
    bool isRequired = true,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 5),
            child: Row(
              children: [
                Text('Phone Number', style: AppTextStyles.label),
                if (isRequired) ...[
                  SizedBox(width: AppSpacings.xxs),
                  Text(
                    '*',
                    style: AppTextStyles.label.copyWith(color: AppColors.error),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 4),
          TextFormField(
            controller: controller,
            validator: isRequired ? _validatePhone : null,
            keyboardType: TextInputType.phone,
            maxLength: 16,
            inputFormatters: [PhoneNumberFormatter()],
            decoration: AppDecorations.inputDecoration(
              hintText: '+92xxxxxxxxxx',
            ),
          ),
        ],
      ),
    );
  }

  static Widget address({required TextEditingController controller}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 5),
            child: Row(
              children: [
                Text('Address', style: AppTextStyles.label),
                SizedBox(width: AppSpacings.xxs),
                Text(
                  '*',
                  style: AppTextStyles.label.copyWith(color: AppColors.error),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          TextFormField(
            controller: controller,
            validator: _addressVal,
            keyboardType: TextInputType.streetAddress,
            maxLength: 100,
            decoration: AppDecorations.inputDecoration(hintText: 'Address'),
          ),
        ],
      ),
    );
  }

  static Widget sosMessage({required TextEditingController controller}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 5),
            child: Row(
              children: [
                Text('SOS Message', style: AppTextStyles.label),
                SizedBox(width: AppSpacings.xxs),
                Text(
                  '*',
                  style: AppTextStyles.label.copyWith(color: AppColors.error),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'This message will be sent when you trigger an SOS alert',
            style: AppTextStyles.caption,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: controller,
            validator: _validateSosMessage,
            maxLength: 500,
            maxLines: 4,
            keyboardType: TextInputType.multiline,
            decoration: AppDecorations.inputDecoration(
              hintText: 'Enter your emergency message...',
              borderRadius: BorderRadius.circular(16.0),
            ).copyWith(contentPadding: const EdgeInsets.all(16)),
          ),
        ],
      ),
    );
  }

  static Widget gender({
    required String? value,
    required ValueChanged<String?> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 5),
            child: Row(
              children: [
                Text('Gender', style: AppTextStyles.label),
                SizedBox(width: AppSpacings.xxs),
                Text(
                  '*',
                  style: AppTextStyles.label.copyWith(color: AppColors.error),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          DropdownButtonFormField<String>(
            value: value,
            validator: (v) => v == null ? 'Please select gender' : null,
            decoration: AppDecorations.inputDecoration(
              hintText: 'Select Gender',
            ),
            items: [
              'Male',
              'Female',
              'Other',
            ].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  static String? _validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Required';
    }
    if (!RegExp(r'^[a-zA-Z\s]+$').hasMatch(value)) {
      return 'Name must contain only alphabets';
    }
    if (value.trim().length < 2) {
      return 'Name must be at least 2 characters';
    }
    return null;
  }

  static String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Required';
    }
    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
      return 'Invalid email format';
    }
    return null;
  }

  static String? _validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Required';
    }

    final cleaned = value.replaceAll(' ', '');

    if (!cleaned.startsWith('+')) {
      return 'Phone must start with +';
    }

    if (cleaned.split('+').length - 1 > 1) {
      return 'Phone can have only one +';
    }

    final digits = cleaned.substring(1);
    if (!RegExp(r'^\d+$').hasMatch(digits)) {
      return 'Invalid phone format';
    }

    if (digits.length < 10) {
      return 'Phone must be at least 10 digits';
    }
    if (digits.length > 15) {
      return 'Phone must not exceed 15 digits';
    }

    return null;
  }

  static String? _validateSosMessage(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'SOS message is required';
    }

    final trimmed = value.trim();
    if (trimmed.length < 10) {
      return 'Message must be at least 10 characters';
    }
    if (trimmed.length > 500) {
      return 'Message must not exceed 500 characters';
    }

    return null;
  }

  static String? _addressVal(String? v) {
    if (v == null || v.trim().isEmpty) return 'Required';
    if (v.trim().length < 10) return 'Address must be at least 10 characters';
    if (!RegExp(r'[a-zA-Z]').hasMatch(v)) {
      return 'Address must contain letters';
    }
    return null;
  }
}

class PhoneNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text;

    // Allow empty input
    if (text.isEmpty) return newValue;

    String formattedText = text;
    int cursorPosition = newValue.selection.end;

    // If text doesn't start with +, add it automatically
    if (!text.startsWith('+')) {
      formattedText = '+$text';
      cursorPosition = cursorPosition + 1; // Adjust cursor for the added +
    }

    // Validate characters after +
    if (formattedText.length > 1) {
      final afterPlus = formattedText.substring(1);
      // Only allow digits and spaces after +
      if (!RegExp(r'^[\d\s]*$').hasMatch(afterPlus)) {
        return oldValue;
      }
    }

    // Prevent multiple + signs
    if (formattedText.split('+').length - 1 > 1) {
      return oldValue;
    }

    return TextEditingValue(
      text: formattedText,
      selection: TextSelection.collapsed(offset: cursorPosition),
    );
  }
}
