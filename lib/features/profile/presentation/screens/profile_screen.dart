import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../shared/widgets/pick_image.dart';

class MyProfileTab extends StatefulWidget {
  const MyProfileTab({super.key});

  @override
  State<MyProfileTab> createState() => _MyProfileTabState();
}

class _MyProfileTabState extends State<MyProfileTab> {
  File? _selectedImage;
  bool _isLoading = false;

  // ========== Pick Image (Unified) ==========
  Future<void> _pickImage(ImageSource source) async {
    setState(() => _isLoading = true);

    try {
      final localPath = await MyPickImage.instance
          .processImageAndReturnLocalPath(source: source);

      if (localPath != null) {
        setState(() {
          _selectedImage = File(localPath);
        });
        print('✅ Image saved locally at: $localPath');
        // Now upload to server if needed
        // await _uploadToServer(localPath);
      } else {
        // Only show error or message if explicitly failed,
        // silently ignore if user cancelled picker (which returns null)
        // You might want to distinguish cancel vs error in your service if needed.
      }
    } catch (e) {
      print('❌ Error uploading image: $e');
      _showError('Error uploading image: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // ========== Show Image Picker Options ==========
  void _showImagePickerOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Camera'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Gallery'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // Profile Picture Display
              GestureDetector(
                onTap: _showImagePickerOptions,
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.grey[300],
                    image: _selectedImage != null
                        ? DecorationImage(
                            image: FileImage(_selectedImage!),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  child: _selectedImage == null
                      ? const Icon(Icons.camera_alt, size: 40)
                      : _isLoading
                      ? const CircularProgressIndicator()
                      : null,
                ),
              ),
              const SizedBox(height: 16),
              if (_isLoading)
                const CircularProgressIndicator()
              else
                ElevatedButton(
                  onPressed: _showImagePickerOptions,
                  child: const Text('Change Profile Picture'),
                ),
              // ... rest of your profile fields
            ],
          ),
        ),
      ),
    );
  }
}
