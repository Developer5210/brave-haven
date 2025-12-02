// lib/features/trusted_contacts/presentation/pages/trusted_contact_editor_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:uuid/uuid.dart';

import '../../../../app/themes/app_styles.dart';
import '../../../../app/themes/colors.dart';
import '../../../../core/constants/strings.dart';
import '../../../../shared/widgets/app_bar.dart';
import '../../../../shared/widgets/button.dart';
import '../../domain/entities/trusted_contact_entity.dart';
import '../widgets/channel_selector.dart';
import '../widgets/contact_picker_button.dart';
import '../widgets/sharing_toggle_card.dart';
import '../widgets/text_input_field.dart';

class TrustedContactEditorScreen extends StatefulWidget {
  final TrustedContactEntity? contact;

  const TrustedContactEditorScreen({super.key, this.contact});

  @override
  State<TrustedContactEditorScreen> createState() =>
      _TrustedContactEditorScreenState();
}

class _TrustedContactEditorScreenState
    extends State<TrustedContactEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _sosMessageController;

  late ContactType _selectedChannel;
  late bool _shareLiveLocation;
  late bool _shareInterestProfile;
  late bool _shareable;

  @override
  void initState() {
    super.initState();
    _initializeFields();
  }

  void _initializeFields() {
    final contact = widget.contact;
    _nameController = TextEditingController(text: contact?.name);
    _phoneController = TextEditingController(text: contact?.phone);
    _sosMessageController = TextEditingController(
      text:
          contact?.sosMessage ??
          'Emergency! I need immediate help. Please check my location and contact me as soon as possible.',
    );
    _selectedChannel = contact?.contactType ?? ContactType.sms;
    _shareLiveLocation = contact?.shareLiveLocation ?? true;
    _shareInterestProfile = contact?.shareInterestProfile ?? true;
    _shareable = contact?.shareable ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _sosMessageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditMode = widget.contact != null;

    return Scaffold(
      appBar: AppBarWidget(
        title: '${isEditMode ? 'Edit' : 'Add'} Trusted Contact',
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildNameField(),
                    _buildPhoneField(),
                    const SizedBox(height: 6),
                    _buildChannelSelector(),
                    const SizedBox(height: 20),
                    _buildSOSMessageField(),
                    const SizedBox(height: 20),
                    _buildSharingSection(),
                    const SizedBox(height: 8),
                    _buildShareableToggle(),
                  ],
                ),
              ),
            ),
          ),
          _buildActionButtons(context),
        ],
      ),
    );
  }

  // ==================== Form Fields ====================

  Widget _buildNameField() {
    return Row(
      children: [
        Expanded(
          child: TextInputField(
            controller: _nameController,
            label: 'Full Name',
            icon: Icons.person_rounded,
            validator: _validateName,
            maxLength: 50,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^[a-zA-Z\s]*$')),
            ],
          ),
        ),
        const SizedBox(width: 8),
        ContactPickerButton(
          onContactPicked: (name, phone) {
            setState(() {
              _nameController.text = name;
              _phoneController.text = phone;
            });
          },
        ),
      ],
    );
  }

  Widget _buildPhoneField() {
    return TextFormField(
      controller: _phoneController,
      keyboardType: TextInputType.phone,
      validator: _validatePhone,
      maxLength: 16,
      inputFormatters: [PhoneNumberFormatter()],
      decoration: InputDecoration(
        label: Text('Phone Number'),
        hintText: '+92xxxxxxxxxx',
        hintStyle: AppStyles.body2(color: MyAppColors.textLight),
        prefixIcon: Icon(
          Icons.phone_rounded,
          color: MyAppColors.themeGrey,
          size: 18,
        ),
        filled: true,
        fillColor: const Color(0xFFF9FAFB),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(
          vertical: 16,
          horizontal: 12,
        ),
      ),
    );
  }

  Widget _buildChannelSelector() {
    return ChannelSelector(
      selectedChannel: _selectedChannel,
      onChannelChanged: (channel) {
        setState(() => _selectedChannel = channel);
      },
    );
  }

  Widget _buildSOSMessageField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('SOS Message', style: AppStyles.body()),
            const SizedBox(width: 4),
            Text('*', style: AppStyles.body3(color: MyAppColors.red)),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'This message will be sent when you trigger an SOS alert',
          style: AppStyles.body4(color: MyAppColors.themeGrey),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _sosMessageController,
          validator: _validateSOSMessage,
          maxLength: 500,
          maxLines: 4,
          keyboardType: TextInputType.multiline,
          decoration: InputDecoration(
            hintText: 'Enter your emergency message...',
            hintStyle: AppStyles.body3(color: MyAppColors.textLight),
            filled: true,
            fillColor: const Color(0xFFF9FAFB),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.all(16),
          ),
        ),
      ],
    );
  }

  Widget _buildSharingSection() {
    return Column(
      children: [
        Center(child: Text(Strings.allowSharingTag, style: AppStyles.body())),
        const SizedBox(height: 20),
        SharingToggleCard(
          icon: Icons.location_on_outlined,
          title: 'Live Location',
          subtitle: 'Share where you are',
          value: _shareLiveLocation,
          color: MyAppColors.pink,
          onChanged: (value) {
            setState(() => _shareLiveLocation = value);
          },
        ),
        const SizedBox(height: 8),
        SharingToggleCard(
          icon: Icons.person_2,
          title: 'Interest Profile',
          subtitle: 'Share your interest profile',
          value: _shareInterestProfile,
          color: MyAppColors.yellow,
          onChanged: (value) {
            setState(() => _shareInterestProfile = value);
          },
        ),
      ],
    );
  }

  Widget _buildShareableToggle() {
    return SharingToggleCard(
      icon: Icons.share_outlined,
      title: 'Send SOS Alert',
      subtitle: 'Receive messages on triggered',
      value: _shareable,
      color: MyAppColors.blue,
      onChanged: (value) {
        setState(() => _shareable = value);
      },
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
      child: Row(
        children: [
          Expanded(
            child: MyButtons.outline(
              height: 50,
              title: Strings.cancel,
              onPressed: () => Navigator.pop(context),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: MyButtons.basic(
              height: 50,
              title: Strings.save,
              onPressed: _handleSave,
            ),
          ),
        ],
      ),
    );
  }

  // ==================== Validation ====================

  String? _validateName(String? value) {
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

  String? _validatePhone(String? value) {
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

  String? _validateSOSMessage(String? value) {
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

  // ==================== Actions ====================

  void _handleSave() {
    if (!_formKey.currentState!.validate()) return;

    if (!_shareLiveLocation && !_shareInterestProfile) {
      _showToggleError();
      return;
    }

    final entity = TrustedContactEntity(
      contactId: widget.contact?.contactId ?? const Uuid().v4(),
      userId: widget.contact?.userId ?? 'user-id',
      name: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      contactType: _selectedChannel,
      shareLiveLocation: _shareLiveLocation,
      shareInterestProfile: _shareInterestProfile,
      sosMessage: _sosMessageController.text.trim(),
      shareable: _shareable,
      isSynced: false,
      lastModifiedAt: DateTime.now(),
    );

    Navigator.pop(context, entity);
  }

  void _showToggleError() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(
              Icons.warning_rounded,
              color: MyAppColors.white,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'At least one sharing option must be enabled',
                style: AppStyles.body3(color: MyAppColors.white),
              ),
            ),
          ],
        ),
        backgroundColor: MyAppColors.red,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        duration: const Duration(seconds: 3),
      ),
    );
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
