// lib/features/interest_profile/data/models/interest_profile_model.dart
import 'dart:convert';

import 'package:dartz/dartz.dart';

import '../../../../core/errors/error.dart';
import '../../domain/entities/interest_profile_entity.dart';
import '../../domain/entities/social_link_entity.dart';
import 'social_link_model.dart';

/// Data model for interest profile with JSON serialization and validation
class InterestProfileModel {
  final String? profileId;
  final String? userId;
  final String? name;
  final String? email;
  final String? phone;
  final String? gender;
  final String? address;
  final List<SocialLinkModel>? socialLinks;
  final String? imageUrl;
  final String? imageLocalPath; // NEW: Local file path
  final bool? isSynced;
  final DateTime? lastModifiedAt;
  final String? syncError;

  const InterestProfileModel({
    this.profileId,
    this.userId,
    this.name,
    this.email,
    this.phone,
    this.gender,
    this.address,
    this.socialLinks,
    this.imageUrl,
    this.imageLocalPath, // NEW
    this.isSynced,
    this.lastModifiedAt,
    this.syncError,
  });

  /// Create a copy with modified fields
  InterestProfileModel copyWith({
    String? profileId,
    String? userId,
    String? name,
    String? email,
    String? phone,
    String? gender,
    String? address,
    List<SocialLinkModel>? socialLinks,
    String? imageUrl,
    String? imageLocalPath, // NEW
    bool? isSynced,
    DateTime? lastModifiedAt,
    String? syncError,
  }) {
    return InterestProfileModel(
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

  /// Validate the model and return error if invalid
  MyError? validate() {
    final errors = <String>[];

    if (profileId?.isEmpty ?? true) errors.add('Profile ID is required');
    if (userId?.isEmpty ?? true) errors.add('User ID is required');
    if (name?.trim().isEmpty ?? true) errors.add('Name is required');
    if (email?.trim().isEmpty ?? true) errors.add('Email is required');
    if (phone?.trim().isEmpty ?? true) errors.add('Phone is required');
    if (gender?.isEmpty ?? true) errors.add('Gender is required');
    if (address?.trim().isEmpty ?? true) errors.add('Address is required');
    if (isSynced == null) errors.add('Sync status is required');
    if (lastModifiedAt == null) errors.add('Date is required');

    if (errors.isNotEmpty) return MyError(errors.join('; '));
    return null;
  }

  /// Convert to JSON for database storage
  Map<String, dynamic> toJson() {
    return {
      'profile_id': profileId,
      'user_id': userId,
      'name': name,
      'email': email,
      'phone': phone,
      'gender': gender,
      'address': address,
      'image_url': imageUrl,
      'image_local_path': imageLocalPath, // NEW
      'social_links': jsonEncode(
        (socialLinks ?? []).map((e) => e.toJson()).toList(),
      ),
      'is_synced': _boolToString(isSynced),
      'last_modified_at': (lastModifiedAt ?? DateTime.now()).toIso8601String(),
      'sync_error': syncError,
    };
  }

  /// Convert from JSON (database row)
  factory InterestProfileModel.fromJson(Map<String, dynamic> json) {
    final linksRaw = json['social_links'];
    final links = _parseSocialLinks(linksRaw);

    return InterestProfileModel(
      profileId: json['profile_id'] as String?,
      userId: json['user_id'] as String?,
      name: json['name'] as String?,
      email: json['email'] as String?,
      phone: json['phone'] as String?,
      gender: json['gender'] as String?,
      address: json['address'] as String?,
      imageUrl: json['image_url'] as String?,
      imageLocalPath: json['image_local_path'] as String?,
      // NEW
      socialLinks: links,
      isSynced: _parseBool(json['is_synced']),
      lastModifiedAt: _parseDate(json['last_modified_at']),
      syncError: json['sync_error'] as String?,
    );
  }

  /// Convert from domain entity
  factory InterestProfileModel.fromEntity(InterestProfileEntity entity) {
    return InterestProfileModel(
      profileId: entity.profileId,
      userId: entity.userId,
      name: entity.name,
      email: entity.email,
      phone: entity.phone,
      gender: entity.gender,
      address: entity.address,
      imageUrl: entity.imageUrl,
      imageLocalPath: entity.imageLocalPath,
      // NEW
      socialLinks: entity.socialLinks
          .map((e) => SocialLinkModel.fromEntity(e))
          .toList(),
      isSynced: entity.isSynced,
      lastModifiedAt: entity.lastModifiedAt,
      syncError: entity.syncError,
    );
  }

  /// Safely convert to domain entity with validation
  Either<MyError, InterestProfileEntity> toEntitySafe() {
    final error = validate();
    if (error != null) return Left(error);

    return Right(
      InterestProfileEntity(
        profileId: profileId!,
        userId: userId!,
        name: name!,
        email: email!,
        phone: phone!,
        gender: gender!,
        address: address!,
        imageUrl: imageUrl,
        imageLocalPath: imageLocalPath,
        // NEW
        socialLinks: (socialLinks ?? [])
            .map((s) => s.toEntity())
            .whereType<SocialLinkEntity>()
            .toList(),
        isSynced: isSynced!,
        lastModifiedAt: lastModifiedAt!,
        syncError: syncError,
      ),
    );
  }

  // ========== Helper Methods ==========

  static String _boolToString(bool? value) {
    return (value ?? false) ? 'true' : 'false';
  }

  static bool _parseBool(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) {
      final normalized = value.trim().toLowerCase();
      return normalized == 'true' || normalized == '1' || normalized == 'yes';
    }
    return false;
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    if (value is int) {
      return DateTime.fromMillisecondsSinceEpoch(value, isUtc: true);
    }

    // Handle Firestore Timestamp
    if (value.runtimeType.toString() == 'Timestamp') {
      try {
        final milliseconds = (value as dynamic).millisecondsSinceEpoch as int;
        return DateTime.fromMillisecondsSinceEpoch(milliseconds, isUtc: true);
      } catch (_) {
        return null;
      }
    }

    return null;
  }

  static List<SocialLinkModel>? _parseSocialLinks(dynamic linksRaw) {
    if (linksRaw == null) return null;

    if (linksRaw is String) {
      try {
        final decoded = jsonDecode(linksRaw) as List<dynamic>?;
        return decoded
            ?.map(
              (e) =>
                  SocialLinkModel.fromJson((e as Map).cast<String, dynamic>()),
            )
            .toList();
      } catch (_) {
        return null;
      }
    }

    if (linksRaw is List) {
      return linksRaw
          .cast<Map<String, dynamic>>()
          .map(SocialLinkModel.fromJson)
          .toList();
    }

    return null;
  }
}
