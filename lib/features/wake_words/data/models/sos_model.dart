// lib/features/wake_words/data/models/sos_model.dart

import 'dart:convert';

import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/sos_entity.dart';

class SosModel {
  final String sosId;
  final String userId;
  final String profileId;
  final String message;
  final String wakeWord;
  final List<String> sentTo;
  final double locationLat;
  final double locationLng;
  final String? locationAddress;
  final bool isSynced;
  final bool delivered;
  final DateTime lastModifiedAt;
  final String? syncError;

  // Profile fields (from JOIN)
  final String? profileName;
  final String? profileEmail;
  final String? profilePhone;
  final String? profileGender;
  final String? profileImageUrl;
  final String? profileImageLocalPath;
  final String? profileAddress;
  final String? profileSocialLinks;

  const SosModel({
    required this.sosId,
    required this.userId,
    required this.profileId,
    required this.message,
    required this.wakeWord,
    required this.sentTo,
    required this.locationLat,
    required this.locationLng,
    this.locationAddress,
    required this.isSynced,
    required this.delivered,
    required this.lastModifiedAt,
    this.syncError,
    this.profileName,
    this.profileEmail,
    this.profilePhone,
    this.profileGender,
    this.profileImageUrl,
    this.profileImageLocalPath,
    this.profileAddress,
    this.profileSocialLinks,
  });

  // ---- Validation ----
  Failure? validate() {
    final errors = <String>[];
    if (sosId.trim().isEmpty) errors.add('SOS ID is required');
    if (userId.trim().isEmpty) errors.add('User ID is required');
    if (profileId.trim().isEmpty) errors.add('Profile ID is required');
    if (message.trim().isEmpty) errors.add('Message is required');
    if (wakeWord.trim().isEmpty) errors.add('Wake word is required');
    if (sentTo.isEmpty) errors.add('Recipients are required');

    if (errors.isNotEmpty) return ValidationFailure(errors.join('; '));
    return null;
  }

  // ---- JSON (SQLite) ----
  Map<String, dynamic> toJson() => {
    'sos_id': sosId,
    'user_id': userId,
    'profile_id': profileId,
    'message': message,
    'wake_word': wakeWord,
    'sent_to': jsonEncode(sentTo),
    'location_lat': locationLat,
    'location_lng': locationLng,
    'location_address': locationAddress,
    'is_synced': isSynced ? 'true' : 'false',
    'delivered': delivered ? 'true' : 'false',
    'last_modified_at': lastModifiedAt.toIso8601String(),
    'sync_error': syncError,
  };

  factory SosModel.fromJson(Map<String, dynamic> json) {
    // Parse sent_to
    List<String> sentToList = [];
    final sentToRaw = json['sent_to'];

    if (sentToRaw is List) {
      // Already a list
      sentToList = sentToRaw.map((e) => e.toString()).toList();
    } else if (sentToRaw is String && sentToRaw.isNotEmpty) {
      try {
        // Try to parse as JSON
        final decoded = jsonDecode(sentToRaw);
        if (decoded is List) {
          sentToList = decoded.map((e) => e.toString()).toList();
        }
      } catch (_) {
        // Fallback: treat as CSV
        sentToList = sentToRaw.split(',').map((e) => e.trim()).toList();
      }
    }

    return SosModel(
      sosId: json['sos_id'] as String,
      userId: json['user_id'] as String,
      profileId: json['profile_id'] as String,
      message: json['message'] as String,
      wakeWord: json['wake_word'] as String,
      sentTo: sentToList,
      locationLat: (json['location_lat'] as num).toDouble(),
      locationLng: (json['location_lng'] as num).toDouble(),
      locationAddress: json['location_address'] as String?,
      isSynced: (json['is_synced'] as String) == 'true',
      delivered: (json['delivered'] as String) == 'true',
      lastModifiedAt: DateTime.parse(json['last_modified_at'] as String),
      syncError: json['sync_error'] as String?,
      // Profile fields
      profileName: json['profile_name'] as String?,
      profileEmail: json['profile_email'] as String?,
      profilePhone: json['profile_phone'] as String?,
      profileGender: json['profile_gender'] as String?,
      profileImageUrl: json['profile_image_url'] as String?,
      profileImageLocalPath: json['profile_image_local_path'] as String?,
      profileAddress: json['profile_address'] as String?,
      profileSocialLinks: json['profile_social_links'] as String?,
    );
  }

  // ---- Firestore ----
  Map<String, dynamic> toFirestore() => {
    'user_id': userId,
    'profile_id': profileId,
    'message': message,
    'wake_word': wakeWord,
    'sent_to': sentTo,
    'location_lat': locationLat,
    'location_lng': locationLng,
    'location_address': locationAddress,
    'delivered': delivered,
    'last_modified_at': lastModifiedAt.toIso8601String(),
  };

  factory SosModel.fromFirestore(String id, Map<String, dynamic> doc) {
    final sentToRaw = doc['sent_to'];
    List<String> sentToList = [];
    if (sentToRaw is List) {
      sentToList = sentToRaw.map((e) => e.toString()).toList();
    }

    return SosModel(
      sosId: id,
      userId: doc['user_id'] as String,
      profileId: doc['profile_id'] as String,
      message: doc['message'] as String,
      wakeWord: doc['wake_word'] as String,
      sentTo: sentToList,
      locationLat: (doc['location_lat'] as num).toDouble(),
      locationLng: (doc['location_lng'] as num).toDouble(),
      locationAddress: doc['location_address'] as String?,
      isSynced: true,
      delivered: doc['delivered'] as bool? ?? false,
      lastModifiedAt: DateTime.parse(doc['last_modified_at'] as String),
      syncError: null,
    );
  }

  // ---- Entity Conversion ----
  Either<Failure, SosEntity> toEntitySafe() {
    final err = validate();
    if (err != null) return Left(err);

    return Right(
      SosEntity(
        sosId: sosId,
        userId: userId,
        profileId: profileId,
        message: message,
        sentTo: sentTo,
        wakeWord: wakeWord,
        locationLat: locationLat,
        locationLng: locationLng,
        locationAddress: locationAddress,
        isSynced: isSynced,
        delivered: delivered,
        lastModifiedAt: lastModifiedAt,
        syncError: syncError,
        profileName: profileName,
        profileEmail: profileEmail,
        profilePhone: profilePhone,
        profileGender: profileGender,
        profileImageUrl: profileImageUrl,
        profileImageLocalPath: profileImageLocalPath,
        profileAddress: profileAddress,
      ),
    );
  }

  SosModel copyWith({
    String? sosId,
    String? userId,
    String? profileId,
    String? message,
    String? wakeWord,
    List<String>? sentTo,
    double? locationLat,
    double? locationLng,
    String? locationAddress,
    bool? isSynced,
    bool? delivered,
    DateTime? lastModifiedAt,
    String? syncError,
    String? profileName,
    String? profileEmail,
    String? profilePhone,
    String? profileGender,
    String? profileImageUrl,
    String? profileImageLocalPath,
    String? profileAddress,
    String? profileSocialLinks,
  }) {
    return SosModel(
      sosId: sosId ?? this.sosId,
      userId: userId ?? this.userId,
      profileId: profileId ?? this.profileId,
      message: message ?? this.message,
      wakeWord: wakeWord ?? this.wakeWord,
      sentTo: sentTo ?? this.sentTo,
      locationLat: locationLat ?? this.locationLat,
      locationLng: locationLng ?? this.locationLng,
      locationAddress: locationAddress ?? this.locationAddress,
      isSynced: isSynced ?? this.isSynced,
      delivered: delivered ?? this.delivered,
      lastModifiedAt: lastModifiedAt ?? this.lastModifiedAt,
      syncError: syncError,
      profileName: profileName ?? this.profileName,
      profileEmail: profileEmail ?? this.profileEmail,
      profilePhone: profilePhone ?? this.profilePhone,
      profileGender: profileGender ?? this.profileGender,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      profileImageLocalPath:
          profileImageLocalPath ?? this.profileImageLocalPath,
      profileAddress: profileAddress ?? this.profileAddress,
      profileSocialLinks: profileSocialLinks ?? this.profileSocialLinks,
    );
  }
}
