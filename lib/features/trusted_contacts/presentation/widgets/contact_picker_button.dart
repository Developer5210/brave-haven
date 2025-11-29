// lib/features/trusted_contacts/presentation/widgets/contact_picker_button.dart

import 'package:flutter/material.dart';
import 'package:flutter_contacts/flutter_contacts.dart';

import '../../../../app/themes/app_styles.dart';
import '../../../../app/themes/colors.dart';
import '../../../../core/constants/assets.dart';
import '../../../../core/native_permission_service.dart';
import '../../../../shared/widgets/spaces.dart';
import 'contact_picker_sheet.dart';
import 'phone_confirmation_dialog.dart';

class ContactPickerButton extends StatefulWidget {
  final Function(String name, String phone) onContactPicked;

  const ContactPickerButton({super.key, required this.onContactPicked});

  @override
  State<ContactPickerButton> createState() => _ContactPickerButtonState();
}

class _ContactPickerButtonState extends State<ContactPickerButton> {
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: _isLoading ? null : _handlePickContact,
      child: Column(
        children: [
          SpaceH10(),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15),
              color: MyAppColors.primary,
            ),
            child: _isLoading
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      color: MyAppColors.white,
                      strokeWidth: 2,
                    ),
                  )
                : Image.asset(MyAssets.contactBook),
          ),
        ],
      ),
    );
  }


  Future<void> _handlePickContact() async {
    setState(() => _isLoading = true);

    try {
      // Request permission
      final granted = await PermissionService.requestContactsPermission();
      if (!granted) {
        if (mounted) {
          _showMessage('Contacts permission denied');
        }
        return;
      }

      // Get contacts
      final contacts = await FlutterContacts.getContacts(
        withProperties: true,
        withPhoto: false,
      );

      if (contacts.isEmpty) {
        if (mounted) {
          _showMessage('No contacts found');
        }
        return;
      }

      // Show confirmation dialog
      if (!mounted) return;
      final shouldProceed = await _showPickDialog();
      if (shouldProceed != true) return;

      // Show contact picker
      if (!mounted) return;
      final selectedContact = await showModalBottomSheet<Contact>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => ContactPickerSheet(contacts: contacts),
      );

      if (selectedContact == null) return;

      // Format and confirm phone
      final phone = selectedContact.phones.isNotEmpty
          ? selectedContact.phones.first.number
          : '';
      final formattedPhone = _formatPhoneNumber(phone);

      if (!mounted) return;
      final confirmedPhone = await showDialog<String>(
        context: context,
        barrierDismissible: false,
        builder: (_) => PhoneConfirmationDialog(
          name: selectedContact.displayName,
          initialPhone: formattedPhone,
        ),
      );

      if (confirmedPhone != null && confirmedPhone.isNotEmpty) {
        widget.onContactPicked(selectedContact.displayName, confirmedPhone);
      }
    } catch (e) {
      if (mounted) {
        _showMessage('Failed to pick contact: $e');
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<bool?> _showPickDialog() {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        backgroundColor: MyAppColors.white,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: MyAppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.contacts_rounded,
                color: MyAppColors.primary,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(child: Text('Pick Contact', style: AppStyles.body())),
          ],
        ),
        content: Text(
          'Select a contact from your phone to fill in the details.',
          style: AppStyles.body3(color: MyAppColors.textGrey),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              'Cancel',
              style: AppStyles.body2(color: MyAppColors.textGrey),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: MyAppColors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              'Continue',
              style: AppStyles.body2(color: MyAppColors.white),
            ),
          ),
        ],
      ),
    );
  }

  String _formatPhoneNumber(String phone) {
    String cleaned = phone.replaceAll(RegExp(r'[\s\-\(\)]'), '');
    cleaned = cleaned.replaceAll('+', '');
    while (cleaned.startsWith('0') && cleaned.length > 1) {
      cleaned = cleaned.substring(1);
    }
    return '+$cleaned';
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }
}
