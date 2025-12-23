import 'dart:io';

import 'package:app/shared/widgets/app_buttons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../app/app_lifecycle_manager.dart';
import '../../../../app/themes/colors.dart';
import '../../../../app/themes/text_styles.dart';
import '../../../../shared/widgets/app_text_fields.dart';
import '../../../../shared/widgets/custom_field_widget.dart';
import '../../../../shared/widgets/pick_image.dart';
import '../../../../shared/widgets/spaces.dart';
import '../../data/models/profile_model.dart';
import '../bloc/profile_bloc.dart';
import '../bloc/profile_event.dart';
import '../bloc/profile_state.dart';

class MyProfileTab extends StatefulWidget {
  const MyProfileTab({super.key});

  @override
  State<MyProfileTab> createState() => _MyProfileTabState();
}

class _MyProfileTabState extends State<MyProfileTab> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  // REMOVED: ImagePicker, _imageFile, _imageBase64 (handled by BLoC now)
  String? _currentUserId;
  String? _profilePicLocalPath; // NEW: Track local path
  String? _profilePicUrl; // NEW: Track URL

  List<String> _redFlags = [];
  List<String> _greenFlags = [];

  bool _downloaded = false;

  // Character count states
  int _nameCharCount = 0;
  int _phoneCharCount = 0;

  @override
  void initState() {
    super.initState();
    _nameController.addListener(_updateNameCharCount);
    _phoneController.addListener(_updatePhoneCharCount);
  }

  @override
  void dispose() {
    _nameController.removeListener(_updateNameCharCount);
    _phoneController.removeListener(_updatePhoneCharCount);
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _updateNameCharCount() {
    setState(() {
      _nameCharCount = _nameController.text.length;
    });
  }

  void _updatePhoneCharCount() {
    setState(() {
      _phoneCharCount = _phoneController.text.length;
    });
  }

  // ========== Pick Image (Unified) ==========
  Future<void> _pickImage(ImageSource source) async {
    try {
      final localPath = await MyPickImage.instance
          .processImageAndReturnLocalPath(source: source);

      if (localPath != null) {
        setState(() {
          _profilePicLocalPath = localPath;
        });
        print('✅ Image picked locally at: $localPath');
      }
    } catch (e) {
      print('❌ Error picking image: $e');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error picking image: $e')));
    }
  }

  // NEW: Simplified image picker - just dispatches event to BLoC
  void _showImagePickerSheet() {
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
              onTap: () {
                Navigator.pop(context);
                // Notify lifecycle manager
                lifecycleManagerKey.currentState?.expectSystemOverlay();
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Gallery'),
              onTap: () {
                Navigator.pop(context);
                // Notify lifecycle manager
                lifecycleManagerKey.currentState?.expectSystemOverlay();
                _pickImage(ImageSource.gallery);
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _showAddFlagDialog({required bool isRedFlag}) {
    final controller = TextEditingController();
    final title = isRedFlag ? 'Add Red Flag' : 'Add Green Flag';
    final hint = isRedFlag
        ? 'e.g., Always late, Disrespectful'
        : 'e.g., Good listener, Honest';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: hint,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          ),
          textCapitalization: TextCapitalization.sentences,
          maxLength: 50,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final text = controller.text.trim();
              if (text.isNotEmpty) {
                setState(() {
                  if (isRedFlag) {
                    _redFlags.add(text);
                  } else {
                    _greenFlags.add(text);
                  }
                });
                Navigator.pop(context);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _removeFlag(int index, {required bool isRedFlag}) {
    setState(() {
      if (isRedFlag) {
        _redFlags.removeAt(index);
      } else {
        _greenFlags.removeAt(index);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProfileBloc, ProfileState>(
      listener: (context, state) {
        if (state is ProfileEmpty) {
          setState(() {
            _currentUserId = null;
            _downloaded = false;
            _profilePicLocalPath = null; // UPDATED
            _profilePicUrl = null; // UPDATED
            _redFlags = [];
            _greenFlags = [];
          });
          _nameController.clear();
          _phoneController.clear();
          _emailController.clear();
        }

        if (state is ProfileLoaded || state is ProfileSuccess) {
          final user = state is ProfileLoaded
              ? state.user
              : (state as ProfileSuccess).user;

          if (user != null) {
            _downloaded = user.downloaded;
            _currentUserId = user.id;
            _nameController.text = user.name;
            _phoneController.text = user.phoneNumber ?? '';
            _emailController.text = user.email;

            setState(() {
              _redFlags = List<String>.from(user.redFlags);
              _greenFlags = List<String>.from(user.greenFlags);
              // UPDATED: Store image paths (not base64)
              _profilePicLocalPath = user.profilePicLocalPath;
              _profilePicUrl = user.profilePicUrl;
            });
          }
        }

        // NEW: Show snackbar on upload success/error
        if (state is ProfileSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: Colors.green,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }

        if (state is ProfileError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: Colors.red,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
      builder: (context, state) {
        final isLoading = state is ProfileLoading;

        // Show loading indicator
        if (isLoading && state.message == null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(color: MyAppColors.primary),
                const SizedBox(height: 16),
                Text('Loading profile...', style: AppStyles.body2()),
              ],
            ),
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Profile Picture - UPDATED
                Center(
                  child: GestureDetector(
                    onTap: isLoading ? null : _showImagePickerSheet,
                    child: Stack(
                      children: [
                        // UPDATED: Use new image loading logic
                        CircleAvatar(
                          radius: 65,
                          backgroundColor: Colors.grey[200],
                          backgroundImage: _getImageProvider(),
                          child: _getImageProvider() == null
                              ? const Icon(
                                  Icons.person,
                                  size: 65,
                                  color: Colors.grey,
                                )
                              : null,
                        ),
                        // Loading indicator overlay during upload
                        if (isLoading &&
                            state.message?.contains('Uploading') == true)
                          Positioned.fill(
                            child: CircleAvatar(
                              radius: 65,
                              backgroundColor: Colors.black54,
                              child: const CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 3,
                              ),
                            ),
                          ),
                        // Edit icon
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: const BoxDecoration(
                              color: Color(0xFF6A1B9A),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.camera_alt,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SpaceH20(),

                // Full Name
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Full Name", style: TextStyle(fontSize: 14)),
                    Text(
                      "$_nameCharCount/50",
                      style: TextStyle(
                        fontSize: 12,
                        color: _nameCharCount > 50 ? Colors.red : Colors.grey,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                CustomTextField(
                  controller: _nameController,
                  showCustomPrefixIcon: true,
                  hintText: 'Your Name',
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\s]')),
                    LengthLimitingTextInputFormatter(50),
                  ],
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter your name';
                    }
                    if (!RegExp(r'^[a-zA-Z\s]+$').hasMatch(value)) {
                      return 'Name must contain only alphabets';
                    }
                    if (value.trim().length < 2) {
                      return 'Name must be at least 2 characters';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Phone Number
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Phone Number (Optional)",
                      style: TextStyle(fontSize: 14),
                    ),
                    Text(
                      "$_phoneCharCount/16",
                      style: TextStyle(
                        fontSize: 12,
                        color: _phoneCharCount > 16 ? Colors.red : Colors.grey,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                CustomTextField(
                  controller: _phoneController,
                  inputType: TextInputType.phone,
                  showCustomPrefixIcon: true,
                  hintText: '+1234567890',
                  inputFormatters: [
                    PhoneNumberFormatter(),
                    LengthLimitingTextInputFormatter(16),
                  ],
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return null; // Optional field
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
                  },
                ),
                const SizedBox(height: 16),

                // Email
                const Text("Email Address", style: TextStyle(fontSize: 14)),
                const SizedBox(height: 8),
                CustomTextField(
                  controller: _emailController,
                  inputType: TextInputType.emailAddress,
                  showCustomPrefixIcon: true,
                  hintText: 'Enter Email Address',
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter your email';
                    }
                    if (!RegExp(
                      r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                    ).hasMatch(value)) {
                      return 'Please enter a valid email address';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),

                // Red Flags Section
                _buildFlagsSection(
                  title: 'Red Flags',
                  subtitle: 'Deal breakers and warning signs',
                  flags: _redFlags,
                  isRedFlag: true,
                  color: Colors.red,
                  icon: Icons.flag,
                ),
                const SizedBox(height: 24),

                // Green Flags Section
                _buildFlagsSection(
                  title: 'Green Flags',
                  subtitle: 'Positive qualities you value',
                  flags: _greenFlags,
                  isRedFlag: false,
                  color: Colors.green,
                  icon: Icons.check_circle,
                ),
                const SpaceH40(),

                // Save Button
                AppButtons.custom(
                  height: 55,
                  onPressed: isLoading
                      ? () {}
                      : () {
                          if (_formKey.currentState!.validate()) {
                            // UPDATED: Don't include image paths in manual update
                            // Image updates are handled by UpdateProfilePictureEvent
                            final user = MyUserModel(
                              id: _currentUserId ?? 'user_id',
                              name: _nameController.text.trim(),
                              email: _emailController.text.trim(),
                              phoneNumber: _phoneController.text.trim().isEmpty
                                  ? null
                                  : _phoneController.text.trim(),
                              profilePicUrl: _profilePicUrl,
                              // Keep existing URL
                              profilePicLocalPath: _profilePicLocalPath,
                              // Keep existing path
                              redFlags: _redFlags,
                              greenFlags: _greenFlags,
                              downloaded: _downloaded,
                            );

                            context.read<ProfileBloc>().add(
                              UpdateProfileEvent(user),
                            );
                          }
                        },
                  text: isLoading ? 'Saving...' : 'Save',
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildFlagsSection({
    required String title,
    required String subtitle,
    required List<String> flags,
    required bool isRedFlag,
    required Color color,
    required IconData icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 8),
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(subtitle, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
        const SizedBox(height: 12),

        Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 100),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withValues(alpha: 0.2), width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (flags.isEmpty)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Text(
                      'No ${isRedFlag ? 'red' : 'green'} flags added yet',
                      style: TextStyle(color: Colors.grey[500], fontSize: 14),
                    ),
                  ),
                )
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: List.generate(
                    flags.length,
                    (index) => _buildFlagChip(
                      flags[index],
                      index,
                      isRedFlag: isRedFlag,
                      color: color,
                    ),
                  ),
                ),
              const SizedBox(height: 8),

              InkWell(
                onTap: () => _showAddFlagDialog(isRedFlag: isRedFlag),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: color.withValues(alpha: 0.3),
                      width: 1,
                      style: BorderStyle.solid,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.add, color: color, size: 18),
                      const SizedBox(width: 4),
                      Text(
                        'Add ${isRedFlag ? 'Red' : 'Green'} Flag',
                        style: TextStyle(
                          color: color,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFlagChip(
    String label,
    int index, {
    required bool isRedFlag,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              label,
              style: TextStyle(fontSize: 13, color: Colors.grey[800]),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 6),
          GestureDetector(
            onTap: () => _removeFlag(index, isRedFlag: isRedFlag),
            child: Icon(Icons.close, size: 16, color: color),
          ),
        ],
      ),
    );
  }

  // UPDATED: New image loading logic
  ImageProvider? _getImageProvider() {
    // Priority 1: Load from local path
    if (_profilePicLocalPath != null && _profilePicLocalPath!.isNotEmpty) {
      final file = File(_profilePicLocalPath!);
      // Check if file exists synchronously (already on device)
      if (file.existsSync()) {
        return FileImage(file);
      }
    }

    // Priority 2: If no local file, image will be downloaded by MyCircularImage
    // For the CircleAvatar here, we just show placeholder
    // The full auto-download logic is in MyCircularImage widget

    return null; // Show default icon
  }
}
