import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class MyShowImage extends StatelessWidget {
  final String? imagePath;
  final String? imageUrl;
  final String? imageAsset;
  final String? imageText;
  final double width;
  final double height;
  final VoidCallback? onTap;
  final bool transparentBackground;
  final BoxShape shape;
  final double boarderRadius;

  const MyShowImage({
    super.key,
    this.imagePath,
    this.imageUrl,
    this.imageAsset,
    this.imageText,
    this.width = 48.0,
    this.height = 48.0,
    this.onTap,
    this.transparentBackground = false,
    this.shape = BoxShape.circle,
    this.boarderRadius = 250,
  });

  String _getInitials() {
    if (imageText == null || imageText!.trim().isEmpty) {
      return '?';
    }
    final trimmed = imageText!.trim();
    if (trimmed.length == 1) {
      return trimmed.toUpperCase();
    }
    return trimmed.substring(0, 2).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(boarderRadius),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            shape: shape,
            gradient: transparentBackground
                ? null
                : const LinearGradient(
                    colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                  ),
            boxShadow: transparentBackground
                ? null
                : [
                    BoxShadow(
                      color: const Color(0xFF6366F1).withValues(alpha: 0.25),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
          ),
          alignment: Alignment.center,
          child: _buildImage(),
        ),
      ),
    );
  }

  Widget _buildImage() {
    // Priority 1: Load from local path
    if (imagePath != null &&
        imagePath!.isNotEmpty &&
        imagePath != 'no-image-path') {
      final file = File(imagePath!);
      if (file.existsSync()) {
        return Image.file(
          file,
          fit: BoxFit.cover,
          width: width,
          height: height,
          errorBuilder: (context, error, stackTrace) {
            return _buildTextAvatar();
          },
        );
      }
    }

    // Priority 2: Load from URL with caching
    if (imageUrl != null &&
        imageUrl!.isNotEmpty &&
        imageUrl != 'no-image-url') {
      return CachedNetworkImage(
        imageUrl: imageUrl!,
        fit: BoxFit.cover,
        width: width,
        height: height,
        placeholder: (context, url) => Center(
          child: SizedBox(
            width: width * 0.4,
            height: height * 0.4,
            child: const CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
        errorWidget: (context, url, error) {
          return _buildTextAvatar();
        },
      );
    }

    // Priority 3: Load from asset
    if (imageAsset != null &&
        imageAsset!.isNotEmpty &&
        imageAsset != 'no-image-asset') {
      return Image.asset(
        imageAsset!,
        fit: BoxFit.cover,
        width: width,
        height: height,
        errorBuilder: (context, error, stackTrace) {
          return _buildTextAvatar();
        },
      );
    }

    // Priority 4: Show text avatar
    return _buildTextAvatar();
  }

  Widget _buildTextAvatar() {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        shape: shape,
        gradient: transparentBackground
            ? null
            : const LinearGradient(
                colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
              ),
        boxShadow: transparentBackground
            ? null
            : [
                BoxShadow(
                  color: const Color(0xFF6366F1).withValues(alpha: 0.25),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      alignment: Alignment.center,
      child: Text(
        _getInitials(),
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w800,
          fontSize: 20,
        ),
      ),
    );
  }
}

// Example usage:
// CircularImage(
//   imagePath: '/path/to/local/image.jpg',
//   size: 60,
//   onTap: () => print('Image tapped'),
// )
//
// CircularImage(
//   imageUrl: 'https://example.com/avatar.jpg',
//   size: 60,
//   onTap: () => Navigator.push(...),
// )
//
// CircularImage(
//   imageText: 'John Doe',
//   size: 60,
//   backgroundColor: Colors.purple,
//   onTap: () => showDialog(...),
// )
//
// CircularImage(
//   size: 60,
//   backgroundColor: Colors.grey,
// )
