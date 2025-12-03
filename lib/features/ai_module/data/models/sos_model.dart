// lib/features/wake_words/data/models/sos_model.dart

import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/sos_entity.dart';
import 'sos_recipient_model.dart';

class SosModel {
  final String sosId;
  final String userId;
  final String profileId;
  final String wakeWord;
  final List<SosRecipientModel> recipients; // ⭐ Changed from sentTo + message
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
    required this.wakeWord,
    required this.recipients,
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
    if (wakeWord.trim().isEmpty) errors.add('Wake word is required');
    if (recipients.isEmpty) errors.add('Recipients are required');

    if (errors.isNotEmpty) return ValidationFailure(errors.join('; '));
    return null;
  }

  // ---- JSON (SQLite) ----
  Map<String, dynamic> toJson() => {
    'sos_id': sosId,
    'user_id': userId,
    'profile_id': profileId,
    'wake_word': wakeWord,
    'sent_to': SosRecipientModel.recipientsToJson(recipients),
    'location_lat': locationLat,
    'location_lng': locationLng,
    'location_address': locationAddress,
    'is_synced': isSynced ? 'true' : 'false',
    'delivered': delivered ? 'true' : 'false',
    'last_modified_at': lastModifiedAt.toIso8601String(),
    'sync_error': syncError,
  };

  factory SosModel.fromJson(Map<String, dynamic> json) {
    // Parse recipients from sent_to JSON
    final sentToRaw = json['sent_to'] as String?;
    final recipients = SosRecipientModel.parseRecipientsList(sentToRaw);

    return SosModel(
      sosId: json['sos_id'] as String,
      userId: json['user_id'] as String,
      profileId: json['profile_id'] as String,
      wakeWord: json['wake_word'] as String,
      recipients: recipients,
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
    'wake_word': wakeWord,
    'recipients': recipients.map((r) => r.toJson()).toList(),
    'location_lat': locationLat,
    'location_lng': locationLng,
    'location_address': locationAddress,
    'delivered': delivered,
    'last_modified_at': lastModifiedAt.toIso8601String(),
  };

  factory SosModel.fromFirestore(String id, Map<String, dynamic> doc) {
    final recipientsRaw = doc['recipients'];
    List<SosRecipientModel> recipientsList = [];

    if (recipientsRaw is List) {
      recipientsList = recipientsRaw
          .map((item) {
            if (item is Map<String, dynamic>) {
              return SosRecipientModel.fromJson(item);
            }
            return null;
          })
          .whereType<SosRecipientModel>()
          .toList();
    }

    return SosModel(
      sosId: id,
      userId: doc['user_id'] as String,
      profileId: doc['profile_id'] as String,
      wakeWord: doc['wake_word'] as String,
      recipients: recipientsList,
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
        wakeWord: wakeWord,
        recipients: recipients,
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
    String? wakeWord,
    List<SosRecipientModel>? recipients,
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
      wakeWord: wakeWord ?? this.wakeWord,
      recipients: recipients ?? this.recipients,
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
