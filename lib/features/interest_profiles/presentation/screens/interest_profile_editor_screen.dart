import 'dart:io';

import 'package:app/core/constants/assets.dart';
import 'package:app/core/errors/error.dart';
import 'package:app/shared/widgets/button.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

import '../../../../app/app_lifecycle_manager.dart';
import '../../../../app/themes/app_styles.dart';
import '../../../../app/themes/colors.dart';
import '../../../../core/constants/strings.dart';
import '../../../../shared/widgets/app_bar.dart';
import '../../../../shared/widgets/app_drop_down.dart';
import '../../../../shared/widgets/pick_image.dart';
import '../../../../shared/widgets/spaces.dart';
import '../../../trusted_contacts/presentation/screens/trusted_contact_editor_screen.dart';
import '../../data/models/interest_profile_model.dart';
import '../../data/models/social_link_model.dart';
import '../../domain/entities/interest_profile_entity.dart';
import '../../domain/entities/social_link_entity.dart';

class InterestProfileEditorScreen extends StatefulWidget {
  final InterestProfileEntity? entity;

  const InterestProfileEditorScreen({super.key, this.entity});

  @override
  State<InterestProfileEditorScreen> createState() =>
      InterestProfileEditorScreenState();
}

class InterestProfileEditorScreenState
    extends State<InterestProfileEditorScreen> {
  final _form = GlobalKey<FormState>();
  final ScrollController _scrollController = ScrollController();

  late final TextEditingController _name;
  late final TextEditingController _phone;
  late final TextEditingController _email;
  late final TextEditingController _address;

  String? _gender;
  final List<_SocialRowData> _socials = [];

  // UPDATED: Changed from base64 to paths
  String? _imageLocalPath;
  String? _imageUrl;
  bool _isUploadingImage = false;

  @override
  void initState() {
    super.initState();
    final m = widget.entity;
    _name = TextEditingController(text: m?.name);
    _phone = TextEditingController(text: m?.phone);
    _email = TextEditingController(text: m?.email);
    _address = TextEditingController(text: m?.address);
    _gender = m?.gender;

    // UPDATED: Load paths instead of base64
    _imageLocalPath = m?.imageLocalPath;
    _imageUrl = m?.imageUrl;

    final existing = m?.socialLinks ?? <SocialLinkEntity>[];
    _socials.addAll(
      existing.map((e) => _SocialRowData(name: e.name, link: e.link)),
    );
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    _address.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // UPDATED: Use MyPickImage service
  Future<void> _pickImage(ImageSource source) async {
    if (_isUploadingImage) return;

    lifecycleManagerKey.currentState?.expectSystemOverlay();
    setState(() => _isUploadingImage = true);
    if (mounted) Navigator.pop(context);

    try {
      final result = await MyPickImage.instance.processImageAndReturnLocalPath(
        source: source,
      );
      if (result != null) {
        setState(() => _imageLocalPath = result);
      }
    } catch (e) {
      // Silent fail
    } finally {
      if (mounted) {
        setState(() => _isUploadingImage = false);
      }
    }
  }

  void _showImagePickerSheet() {
    if (_isUploadingImage) return;

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Choose Photo',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Camera'),
              onTap: () => _pickImage(ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Gallery'),
              onTap: () => _pickImage(ImageSource.gallery),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _showAddSocialSheet() {
    showModalBottomSheet(
      backgroundColor: MyAppColors.white,
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => const _SocialMediaSelector(),
    ).then((selected) {
      if (selected is String) {
        setState(() => _socials.add(_SocialRowData(name: selected, link: '')));
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_scrollController.hasClients) {
            _scrollController.animateTo(
              _scrollController.position.maxScrollExtent,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOut,
            );
          }
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.entity != null;

    return Scaffold(
      appBar: AppBarWidget(
        title: isEdit ? Strings.editPartnerProfile : Strings.addPartnerProfile,
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                controller: _scrollController,
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 100),
                child: Form(
                  key: _form,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: GestureDetector(
                          onTap: _isUploadingImage
                              ? null
                              : _showImagePickerSheet,
                          child: Stack(
                            children: [
                              CircleAvatar(
                                radius: 50,
                                backgroundColor: Colors.grey[200],
                                backgroundImage: _getImageProvider(),
                                child: _getImageProvider() == null
                                    ? const Icon(
                                        Icons.person,
                                        size: 50,
                                        color: Colors.grey,
                                      )
                                    : null,
                              ),
                              // UPDATED: Show loading during upload
                              if (_isUploadingImage)
                                Positioned.fill(
                                  child: CircleAvatar(
                                    radius: 50,
                                    backgroundColor: Colors.black54,
                                    child: const SizedBox(
                                      width: 30,
                                      height: 30,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 3,
                                      ),
                                    ),
                                  ),
                                ),
                              if (!_isUploadingImage)
                                Positioned(
                                  bottom: 0,
                                  right: 0,
                                  child: Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: const BoxDecoration(
                                      color: MyAppColors.primary,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.camera_alt,
                                      color: Colors.white,
                                      size: 16,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      _buildTextField(
                        _name,
                        'Full Name',
                        Icons.person_rounded,
                        validator: _nameVal,
                        TextInputType.name,
                        maxLength: 50,
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(
                            RegExp(r'^[a-zA-Z\s]*$'),
                          ),
                        ],
                      ),
                      _buildTextField(
                        _phone,
                        'Phone Number',
                        Icons.phone_rounded,
                        validator: _phoneVal,
                        TextInputType.phone,
                        maxLength: 16,
                        inputFormatters: [PhoneNumberFormatter()],
                      ),

                      AppDropdownButton<String>(
                        label: 'Select Gender',
                        value: _gender,
                        isRequired: true,
                        prefixIcon: const Icon(
                          Icons.wc_rounded,
                          color: Colors.grey,
                        ),
                        items: ['Male', 'Female', 'Other']
                            .map(
                              (e) => DropdownMenuItem(value: e, child: Text(e)),
                            )
                            .toList(),
                        onChanged: (v) => setState(() => _gender = v),
                        validator: (v) =>
                            v == null ? 'Please select gender' : null,
                      ),

                      _buildTextField(
                        _email,
                        'Email',
                        Icons.email_rounded,
                        validator: _emailVal,
                        TextInputType.emailAddress,
                        maxLength: 100,
                      ),
                      _buildTextField(
                        _address,
                        'Address',
                        Icons.location_on_rounded,
                        validator: _addressVal,
                        TextInputType.streetAddress,
                        maxLength: 200,
                      ),

                      const SizedBox(height: 24),

                      Text('Add social media links', style: AppStyles.body2()),
                      IconButton(
                        onPressed: _showAddSocialSheet,
                        icon: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: MyAppColors.white,
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(color: MyAppColors.primary),
                          ),
                          child: const Icon(
                            Icons.add,
                            color: MyAppColors.primary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      ..._socials.map(
                        (data) => _SocialLinkRow(
                          key: ValueKey('${data.name}-${data.link}'),
                          data: data,
                          onRemove: () => setState(() => _socials.remove(data)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            Container(
              color: Colors.white,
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
                      onPressed: _isUploadingImage ? () {} : _onSave,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // UPDATED: Load from local file
  ImageProvider? _getImageProvider() {
    if (_imageLocalPath != null && _imageLocalPath!.isNotEmpty) {
      final file = File(_imageLocalPath!);
      if (file.existsSync()) {
        return FileImage(file);
      }
    }
    return null;
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    IconData icon,
    TextInputType? keyboardType, {
    String? Function(String?)? validator,
    int? maxLength,
    List<TextInputFormatter>? inputFormatters,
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
            maxLines: 1,
            inputFormatters: inputFormatters,
            decoration: InputDecoration(
              hintText: label == 'Phone Number' ? '+92xxxxxxxxxx' : label,
              hintStyle: AppStyles.body2(color: MyAppColors.textLight),
              prefixIcon: Icon(icon, color: MyAppColors.themeGrey, size: 18),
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
          ),
        ],
      ),
    );
  }

  String? _nameVal(String? v) {
    if (v == null || v.trim().isEmpty) return 'Required';
    if (!RegExp(r'^[a-zA-Z\s]+$').hasMatch(v)) {
      return 'Name must contain only alphabets';
    }
    if (v.trim().length < 2) return 'Name must be at least 2 characters';
    return null;
  }

  String? _phoneVal(String? v) {
    if (v == null || v.trim().isEmpty) return 'Required';
    final cleaned = v.replaceAll(' ', '');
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
    if (digits.length < 10) return 'Phone must be at least 10 digits';
    if (digits.length > 15) return 'Phone must not exceed 15 digits';
    return null;
  }

  String? _emailVal(String? v) {
    if (v == null || v.trim().isEmpty) return 'Required';
    if (v.length > 100) return 'Email too long';
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    if (!emailRegex.hasMatch(v.trim())) {
      return 'Invalid email format';
    }
    return null;
  }

  String? _addressVal(String? v) {
    if (v == null || v.trim().isEmpty) return 'Required';
    if (v.trim().length < 10) return 'Address must be at least 10 characters';
    if (!RegExp(r'[a-zA-Z]').hasMatch(v)) {
      return 'Address must contain letters';
    }
    return null;
  }

  // UPDATED: Save with paths instead of base64
  void _onSave() {
    if (!_form.currentState!.validate()) return;

    final socials = _socials
        .where((s) => s.link.trim().isNotEmpty)
        .map((s) => SocialLinkModel(name: s.name, link: s.link.trim()))
        .toList();

    final model = InterestProfileModel(
      userId: widget.entity?.userId ?? 'user-id',
      profileId: widget.entity?.profileId ?? Uuid().v4(),
      name: _name.text.trim(),
      email: _email.text.trim(),
      phone: _phone.text.trim(),
      address: _address.text.trim(),
      gender: _gender ?? 'male',
      socialLinks: socials,
      imageUrl: _imageUrl ?? widget.entity?.imageUrl,
      imageLocalPath: _imageLocalPath ?? widget.entity?.imageLocalPath,
      lastModifiedAt: DateTime.now(),
      isSynced: false,
      syncError: null,
    );

    MyError? error;
    InterestProfileEntity? entity;
    model.toEntitySafe().fold((er) => error = er, (en) => entity = en);

    if (entity == null || error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Model conversion error: ${error?.message}'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    Navigator.pop(context, entity);
  }
}

// Rest of the classes remain unchanged
class _SocialMediaSelector extends StatelessWidget {
  const _SocialMediaSelector();

  final List<Map<String, dynamic>> _platforms = const [
    {'name': 'Instagram', 'icon': MyAssets.insta, 'color': Color(0xFFE4405F)},
    {'name': 'Facebook', 'icon': MyAssets.faceBook, 'color': Color(0xFF1877F2)},
    {'name': 'X', 'icon': MyAssets.x, 'color': Colors.black},
    {'name': 'LinkedIn', 'icon': MyAssets.linkedIn, 'color': Color(0xFF0A66C2)},
    {'name': 'TikTok', 'icon': MyAssets.tikTok, 'color': Colors.black},
    {'name': 'Reddit', 'icon': MyAssets.redit, 'color': Color(0xFFFF4500)},
    {'name': 'Snapchat', 'icon': MyAssets.snapChat, 'color': Color(0xFFFFFC00)},
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
              const Spacer(),
              Text('Add Social Media', style: AppStyles.body()),
              const Spacer(),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: _platforms.map((p) {
              return GestureDetector(
                onTap: () => Navigator.pop(context, p['name']),
                child: Column(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: (p['color'] as Color).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: (p['color'] as Color).withValues(alpha: 0.3),
                        ),
                      ),
                      child: Image.asset(
                        p['icon'] as String,
                        width: 32,
                        height: 32,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      p['name'] as String,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

class _SocialLinkRow extends StatefulWidget {
  final _SocialRowData data;
  final VoidCallback onRemove;

  const _SocialLinkRow({required this.data, required this.onRemove, super.key});

  @override
  State<_SocialLinkRow> createState() => _SocialLinkRowState();
}

class _SocialLinkRowState extends State<_SocialLinkRow> {
  late final TextEditingController _controller;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.data.link);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.data.link.isEmpty) {
        _focusNode.requestFocus();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  String _getIcon(String p) {
    switch (p) {
      case 'Instagram':
        return MyAssets.insta;
      case 'Facebook':
        return MyAssets.faceBook;
      case 'X':
        return MyAssets.x;
      case 'LinkedIn':
        return MyAssets.linkedIn;
      case 'TikTok':
        return MyAssets.tikTok;
      case 'Reddit':
        return MyAssets.redit;
      case 'Snapchat':
        return MyAssets.snapChat;
      default:
        return MyAssets.link;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        children: [
          Image.asset(_getIcon(widget.data.name), scale: 2.5),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: _controller,
              focusNode: _focusNode,
              maxLength: 200,
              decoration: const InputDecoration(
                hintText: 'Enter link or username',
                border: InputBorder.none,
                isDense: true,
                counterText: '',
              ),
              onChanged: (v) => widget.data.link = v,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, color: Colors.red, size: 20),
            onPressed: widget.onRemove,
          ),
        ],
      ),
    );
  }
}

class _SocialRowData {
  String name;
  String link;

  _SocialRowData({required this.name, required this.link});
}
