// lib/features/interest_profile/domain/entities/interest_profile_entity.dart

import 'social_link_entity.dart';

/// Domain entity representing an interest profile
class InterestProfileEntity {
  final String profileId;
  final String userId;
  final String name;
  final String email;
  final String phone;
  final String gender;
  final String address;
  final List<SocialLinkEntity> socialLinks;
  final String? imageUrl;
  final String? imageLocalPath; // NEW: Local file path
  final bool isSynced;
  final DateTime lastModifiedAt;
  final String? syncError;

  const InterestProfileEntity({
    required this.profileId,
    required this.userId,
    required this.name,
    required this.email,
    required this.phone,
    required this.gender,
    required this.address,
    required this.socialLinks,
    required this.isSynced,
    required this.lastModifiedAt,
    this.imageUrl,
    this.imageLocalPath, // NEW
    this.syncError,
  });

  /// Create a copy with modified fields
  InterestProfileEntity copyWith({
    String? profileId,
    String? userId,
    String? name,
    String? email,
    String? phone,
    String? gender,
    String? address,
    List<SocialLinkEntity>? socialLinks,
    String? imageUrl,
    String? imageLocalPath, // NEW
    bool? isSynced,
    DateTime? lastModifiedAt,
    String? syncError,
  }) {
    return InterestProfileEntity(
      profileId: profileId ?? this.profileId,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      gender: gender ?? this.gender,
      address: address ?? this.address,
      socialLinks: socialLinks ?? this.socialLinks,
      imageUrl: imageUrl ?? this.imageUrl,
      imageLocalPath: imageLocalPath ?? this.imageLocalPath,
      // NEW
      isSynced: isSynced ?? this.isSynced,
      lastModifiedAt: lastModifiedAt ?? this.lastModifiedAt,
      syncError: syncError ?? this.syncError,
    );
  }
}
