// lib/features/trusted_contacts/presentation/widgets/phone_confirmation_dialog.dart

import 'package:flutter/material.dart';

import '../../../../app/themes/colors.dart';
import '../../../../app/themes/text_styles.dart';
import '../../../../shared/widgets/app_text_fields.dart';

class PhoneConfirmationDialog extends StatefulWidget {
  final String name;
  final String initialPhone;

  const PhoneConfirmationDialog({
    super.key,
    required this.name,
    required this.initialPhone,
  });

  @override
  State<PhoneConfirmationDialog> createState() =>
      _PhoneConfirmationDialogState();
}

class _PhoneConfirmationDialogState extends State<PhoneConfirmationDialog> {
  late final TextEditingController _phoneController;

  @override
  void initState() {
    super.initState();
    _phoneController = TextEditingController(text: widget.initialPhone);
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => false,
      child: AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        backgroundColor: MyAppColors.white,
        title: _buildTitle(),
        content: _buildContent(),
        actions: _buildActions(),
      ),
    );
  }

  Widget _buildTitle() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: MyAppColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(
            Icons.phone_rounded,
            color: MyAppColors.primary,
            size: 20,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(child: Text('Confirm Contact', style: AppStyles.body())),
      ],
    );
  }

  Widget _buildContent() {
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildNameCard(),
          const SizedBox(height: 16),
          Text(
            'Phone number has been formatted. You can edit if needed:',
            style: AppStyles.body3(color: MyAppColors.textGrey),
          ),
          const SizedBox(height: 12),
          _buildPhoneField(),
          const SizedBox(height: 12),
          _buildHintCard(),
        ],
      ),
    );
  }

  Widget _buildNameCard() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: MyAppColors.primary.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.person_rounded,
            color: MyAppColors.primary,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              widget.name,
              style: AppStyles.body2(color: MyAppColors.primary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhoneField() {
    return TextFormField(
      controller: _phoneController,
      keyboardType: TextInputType.phone,
      maxLength: 16,
      autofocus: false,
      inputFormatters: [PhoneNumberFormatter()],
      decoration: InputDecoration(
        prefixIcon: const Icon(
          Icons.edit_rounded,
          color: MyAppColors.primary,
          size: 18,
        ),
        filled: true,
        fillColor: const Color(0xFFF9FAFB),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: MyAppColors.primary),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: MyAppColors.primary.withValues(alpha: 0.3),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: MyAppColors.primary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          vertical: 16,
          horizontal: 12,
        ),
      ),
    );
  }

  Widget _buildHintCard() {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: MyAppColors.themeLightGrey,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.info_outline,
            size: 16,
            color: MyAppColors.themeGrey,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Must start with + and contain 10-15 digits',
              style: AppStyles.body4(color: MyAppColors.themeGrey),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildActions() {
    return [
      TextButton(
        onPressed: () => Navigator.pop(context, null),
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        ),
        child: Text(
          'Cancel',
          style: AppStyles.body2(color: MyAppColors.textGrey),
        ),
      ),
      ElevatedButton(
        onPressed: _handleConfirm,
        style: ElevatedButton.styleFrom(
          backgroundColor: MyAppColors.primary,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: Text(
          'Confirm',
          style: AppStyles.body2(color: MyAppColors.white),
        ),
      ),
    ];
  }

  void _handleConfirm() {
    final phone = _phoneController.text.trim();
    Navigator.pop(context, phone);
  }
}
