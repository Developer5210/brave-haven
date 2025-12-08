// lib/features/trusted_contacts/presentation/pages/trusted_contact_editor_screen.dart

import 'package:app/shared/widgets/app_buttons.dart';
import 'package:app/shared/widgets/app_text_fields.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../../../../app/themes/app_colors.dart';
import '../../../../app/themes/colors.dart';
import '../../../../app/themes/text_styles.dart';
import '../../../../core/constants/strings.dart';
import '../../../../shared/widgets/app_bar.dart';
import '../../../../shared/widgets/app_confirmation_dialog.dart';
import '../../domain/entities/trusted_contact_entity.dart';
import '../widgets/channel_selector.dart';
import '../widgets/contact_picker_button.dart';
import '../widgets/sharing_toggle_card.dart';

class ContactEditorResult {
  final TrustedContactEntity? contact;
  final bool isDeleted;

  ContactEditorResult({this.contact, this.isDeleted = false});
}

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

  void _handleDelete() async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AppConfirmationDialog(type: DialogType.delete),
    );

    if (shouldDelete == true && mounted) {
      Navigator.pop(context, ContactEditorResult(isDeleted: true));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditMode = widget.contact != null;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBars.simple(
        context,
        scrolledUnder: true,
        title: '${isEditMode ? 'Edit' : 'Add'} Trusted Contact',
        actions: [
          if (isEditMode)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: AppButtons.icon(
                isCircle: false,
                backgroundColor: AppColors.error,
                icon: CupertinoIcons.delete,
                onPressed: _handleDelete,
              ),
            ),
        ],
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
                    Row(
                      children: [
                        Expanded(
                          child: AppTextFields.name(
                            controller: _nameController,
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
                    ),
                    AppTextFields.phone(controller: _phoneController),
                    const SizedBox(height: 6),
                    CustomSelectionTiles(
                      title: 'Alert Channel',
                      options: [
                        SelectionTile(
                          title: 'SMS Only',
                          subtitle: 'Send alert via text message',
                          icon: CupertinoIcons.chat_bubble,
                        ),
                        SelectionTile(
                          title: 'Whatsapp Only',
                          subtitle: 'Send alert via text message',
                          icon: CupertinoIcons.paperplane,
                        ),
                        SelectionTile(
                          title: 'SMS + Whatsapp',
                          subtitle: 'Send alert via text message',
                          icon: CupertinoIcons.chat_bubble_2,
                        ),
                      ],
                      initialSelected: ContactType.values.indexOf(
                        _selectedChannel,
                      ),
                      onChanged: (index) =>
                          _selectedChannel = ContactType.values[index],
                    ),
                    const SizedBox(height: 20),
                    AppTextFields.sosMessage(controller: _sosMessageController),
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
          title: 'Partner Profile',
          subtitle: 'Share your Partner Profile',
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
            child: AppButtons.custom(
              height: 50,
              text: Strings.cancel,
              isOutlined: true,
              onPressed: () => Navigator.pop(context),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: AppButtons.custom(
              height: 50,
              text: Strings.save,
              onPressed: _handleSave,
            ),
          ),
        ],
      ),
    );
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

    Navigator.pop(context, ContactEditorResult(contact: entity));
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
