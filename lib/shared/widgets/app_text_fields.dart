import 'package:app/app/themes/app_colors.dart';
import 'package:app/app/themes/app_decorations.dart';
import 'package:app/app/themes/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:app/shared/utils/country_data.dart';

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
    return PhoneFieldWrapper(
      controller: controller,
      isRequired: isRequired,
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

class PhoneFieldWrapper extends StatefulWidget {
  final TextEditingController controller;
  final bool isRequired;

  const PhoneFieldWrapper({
    super.key,
    required this.controller,
    required this.isRequired,
  });

  @override
  State<PhoneFieldWrapper> createState() => _PhoneFieldWrapperState();
}

class _PhoneFieldWrapperState extends State<PhoneFieldWrapper> {
  late TextEditingController _localController;
  late Country _selectedCountry;
  bool _isSelfUpdating = false;

  @override
  void initState() {
    super.initState();
    _localController = TextEditingController();
    _initFromController();
    widget.controller.addListener(_onExternalControllerChanged);
  }

  @override
  void didUpdateWidget(PhoneFieldWrapper oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onExternalControllerChanged);
      widget.controller.addListener(_onExternalControllerChanged);
      _initFromController();
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onExternalControllerChanged);
    _localController.dispose();
    super.dispose();
  }

  void _initFromController() {
    final parsed = CountryData.parse(widget.controller.text);
    _selectedCountry = parsed.country;

    String local = parsed.localNumber;
    if (local.startsWith('0') && local.length > 1) {
      local = local.substring(1);
    }
    _localController.text = local;
  }

  void _onExternalControllerChanged() {
    if (_isSelfUpdating) return;
    setState(() {
      _initFromController();
    });
  }

  void _updateFullNumber() {
    _isSelfUpdating = true;
    String local = _localController.text.trim().replaceAll(' ', '');

    // Automatically strip leading zero if user types it
    if (local.startsWith('0') && local.length > 1) {
      local = local.substring(1);
      _localController.value = TextEditingValue(
        text: local,
        selection: TextSelection.collapsed(offset: local.length),
      );
    }

    final fullNumber = local.isEmpty ? '' : '${_selectedCountry.dialCode}$local';

    if (widget.controller.text != fullNumber) {
      widget.controller.text = fullNumber;
    }
    _isSelfUpdating = false;
  }

  void _onLocalTextChanged(String val) {
    if (_isSelfUpdating) return;

    String cleaned = val.trim();
    if (cleaned.startsWith('+') || cleaned.startsWith('00')) {
      final parsed = CountryData.parse(cleaned);
      setState(() {
        _selectedCountry = parsed.country;
      });
      _isSelfUpdating = true;
      _localController.text = parsed.localNumber;
      _localController.selection = TextSelection.collapsed(offset: parsed.localNumber.length);
      _isSelfUpdating = false;
      _updateFullNumber();
      return;
    }

    _updateFullNumber();
  }

  String? _validateInput(String? value) {
    final local = _localController.text.trim().replaceAll(' ', '');
    if (widget.isRequired && local.isEmpty) {
      return 'Required';
    }
    if (local.isNotEmpty) {
      if (!RegExp(r'^\d+$').hasMatch(local)) {
        return 'Invalid digits';
      }
      if (local.length < _selectedCountry.minLength) {
        if (_selectedCountry.minLength == _selectedCountry.maxLength) {
          return 'Must be ${_selectedCountry.minLength} digits';
        }
        return 'Must be at least ${_selectedCountry.minLength} digits';
      }
      if (local.length > _selectedCountry.maxLength) {
        if (_selectedCountry.minLength == _selectedCountry.maxLength) {
          return 'Must be ${_selectedCountry.maxLength} digits';
        }
        return 'Must not exceed ${_selectedCountry.maxLength} digits';
      }
    }
    return null;
  }

  Future<void> _showCountryPicker() async {
    final selected = await showModalBottomSheet<Country>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _CountryPickerBottomSheet(
        selectedCountry: _selectedCountry,
      ),
    );

    if (selected != null && mounted) {
      setState(() {
        _selectedCountry = selected;
      });
      _updateFullNumber();
    }
  }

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
                Text('Phone Number', style: AppTextStyles.label),
                if (widget.isRequired) ...[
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
            controller: _localController,
            validator: _validateInput,
            keyboardType: TextInputType.phone,
            onChanged: _onLocalTextChanged,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
            ],
            decoration: AppDecorations.inputDecoration(
              hintText: _selectedCountry.example,
              prefixIcon: InkWell(
                onTap: _showCountryPicker,
                borderRadius: BorderRadius.circular(100),
                child: Container(
                  padding: const EdgeInsets.only(left: 16, right: 8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _selectedCountry.flag,
                        style: const TextStyle(fontSize: 18),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _selectedCountry.dialCode,
                        style: AppTextStyles.bodyMedium.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 2),
                      const Icon(
                        Icons.arrow_drop_down,
                        size: 20,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 8),
                      Container(
                        height: 20,
                        width: 1,
                        color: AppColors.borderLight,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CountryPickerBottomSheet extends StatefulWidget {
  final Country selectedCountry;

  const _CountryPickerBottomSheet({
    required this.selectedCountry,
  });

  @override
  State<_CountryPickerBottomSheet> createState() =>
      __CountryPickerBottomSheetState();
}

class __CountryPickerBottomSheetState extends State<_CountryPickerBottomSheet> {
  late TextEditingController _searchController;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
    final query = _searchQuery.toLowerCase().trim();
    final filteredCountries = CountryData.countries.where((c) {
      return c.name.toLowerCase().contains(query) ||
          c.dialCode.contains(query) ||
          c.code.toLowerCase().contains(query);
    }).toList();

    return Padding(
      padding: EdgeInsets.only(bottom: keyboardHeight),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.7,
        ),
        decoration: const BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.borderMedium,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Row(
                children: [
                  const Text(
                    'Select Country',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close, color: AppColors.textSecondary),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: TextFormField(
                controller: _searchController,
                autofocus: true,
                onChanged: (val) {
                  setState(() {
                    _searchQuery = val;
                  });
                },
                decoration: InputDecoration(
                  hintText: 'Search country or dialing code...',
                  hintStyle: AppTextStyles.bodyMedium.copyWith(color: AppColors.textTertiary),
                  prefixIcon: const Icon(Icons.search, color: AppColors.textSecondary),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, color: AppColors.textSecondary),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {
                              _searchQuery = '';
                            });
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: AppColors.background.withOpacity(0.3),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: filteredCountries.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24.0),
                        child: Text(
                          'No countries found',
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    )
                  : ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      itemCount: filteredCountries.length,
                      itemBuilder: (context, index) {
                        final country = filteredCountries[index];
                        final isSelected = country == widget.selectedCountry;

                        return Container(
                          margin: const EdgeInsets.symmetric(vertical: 2),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            color: isSelected
                                ? AppColors.primary.withOpacity(0.08)
                                : Colors.transparent,
                          ),
                          child: ListTile(
                            onTap: () => Navigator.pop(context, country),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            hoverColor: AppColors.primary.withOpacity(0.04),
                            leading: Text(
                              country.flag,
                              style: const TextStyle(fontSize: 24),
                            ),
                            title: Text(
                              country.name,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.normal,
                                color: isSelected
                                    ? AppColors.primaryDark
                                    : AppColors.textPrimary,
                              ),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  country.dialCode,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: isSelected
                                        ? FontWeight.w600
                                        : FontWeight.normal,
                                    color: isSelected
                                        ? AppColors.primary
                                        : AppColors.textSecondary,
                                  ),
                                ),
                                if (isSelected) ...[
                                  const SizedBox(width: 8),
                                  const Icon(
                                    Icons.check_circle_rounded,
                                    color: AppColors.primary,
                                    size: 20,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
