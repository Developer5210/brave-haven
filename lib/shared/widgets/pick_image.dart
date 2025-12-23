import 'dart:io';

import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../../core/errors/error.dart';

/// Service to handle all image-related operations following local-first architecture
class MyPickImage {
  static final MyPickImage instance = MyPickImage._();

  MyPickImage._();

  final ImagePicker _picker = ImagePicker();

  // ========== Pick Image from Gallery ==========
  Future<File?> pickImageFromGallery() async {
    try {
      final XFile? xFile = await _picker.pickImage(
        source: ImageSource.gallery,
        requestFullMetadata: false,
      );

      if (xFile == null) return null;

      return File(xFile.path);
    } catch (e) {
      print('Error picking image from gallery: $e');
      return null;
    }
  }

  // ========== Pick Image from Camera ==========
  Future<File?> pickImageFromCamera() async {
    try {
      final XFile? xFile = await _picker.pickImage(
        source: ImageSource.camera,
        requestFullMetadata: false,
      );

      if (xFile == null) return null;

      return File(xFile.path);
    } catch (e) {
      print('Error picking image from camera: $e');
      return null;
    }
  }

  // ========== Compress and Save Image Locally ==========
  Future<String?> compressAndSaveLocally({required File imageFile}) async {
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final imagesDir = Directory('${appDir.path}/images');

      if (!await imagesDir.exists()) {
        await imagesDir.create(recursive: true);
      }

      final localPath = '${imagesDir.path}/${const Uuid().v4()}.jpg';

      final compressedFile = await FlutterImageCompress.compressAndGetFile(
        imageFile.absolute.path,
        localPath,
        quality: 85,
        minWidth: 800,
        minHeight: 800,
        format: CompressFormat.jpeg,
      );

      if (compressedFile == null) {
        print('Compression returned null for: ${imageFile.path}');
        return null;
      }

      return localPath;
    } catch (e) {
      print('Error compressing and saving image: $e');
      return null;
    }
  }

  // ========== Delete Local Image ==========
  Future<MyError?> deleteLocalImage({required String localPath}) async {
    try {
      final file = File(localPath);
      if (await file.exists()) {
        await file.delete();
      }
      return null;
    } catch (e) {
      print('Error deleting local image: $e');
      return MyError('Unable to delete local image');
    }
  }

  // ========== Check if Local Image Exists ==========
  Future<bool> localImageExists(String localPath) async {
    try {
      final file = File(localPath);
      return await file.exists();
    } catch (e) {
      print('Error checking if image exists: $e');
      return false;
    }
  }

  // ========== Profile Image: Pick and Save Locally Only ==========
  Future<String?> processImageAndReturnLocalPath({
    required ImageSource source,
  }) async {
    try {
      // Step 1: Pick image
      File? imageFile;
      if (source == ImageSource.gallery) {
        imageFile = await pickImageFromGallery();
      } else {
        imageFile = await pickImageFromCamera();
      }

      if (imageFile == null) return null;

      // Step 2: Compress and save locally
      final localPath = await compressAndSaveLocally(imageFile: imageFile);

      return localPath;
    } catch (e) {
      print('Error processing image: $e');
      return null;
    }
  }
}
