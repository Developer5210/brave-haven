// lib/features/wake_words/data/models/evidence_model.dart

import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../domain/entities/evidence_entity.dart';

class EvidenceModel {
  final String evidenceId;
  final String userId;
  final String profileId;
  final String? recordingPath;
  final String? recordingUrl;
  final String wakeWord;
  final String? waveForms;
  final bool isSynced;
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

  const EvidenceModel({
    required this.evidenceId,
    required this.userId,
    required this.profileId,
    this.recordingPath,
    this.recordingUrl,
    required this.wakeWord,
    this.waveForms,
    required this.isSynced,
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
    if (evidenceId.trim().isEmpty) errors.add('Evidence ID is required');
    if (userId.trim().isEmpty) errors.add('User ID is required');
    if (profileId.trim().isEmpty) errors.add('Profile ID is required');
    if (wakeWord.trim().isEmpty) errors.add('Wake word is required');

    if ((recordingPath?.trim().isEmpty ?? true) &&
        (recordingUrl?.trim().isEmpty ?? true)) {
      errors.add('Either recording path or recording URL is required');
    }

    if (errors.isNotEmpty) return ValidationFailure(errors.join('; '));
    return null;
  }

  // ---- JSON (SQLite) ----
  Map<String, dynamic> toJson() => {
    'evidence_id': evidenceId,
    'user_id': userId,
    'profile_id': profileId,
    'recording_path': recordingPath,
    'recording_url': recordingUrl,
    'wake_word': wakeWord,
    'wave_forms': waveForms,
    'is_synced': isSynced ? 'true' : 'false',
    'last_modified_at': lastModifiedAt.toIso8601String(),
    'sync_error': syncError,
  };

  factory EvidenceModel.fromJson(Map<String, dynamic> json) {
    return EvidenceModel(
      evidenceId: json['evidence_id'] as String,
      userId: json['user_id'] as String,
      profileId: json['profile_id'] as String,
      recordingPath: json['recording_path'] as String?,
      recordingUrl: json['recording_url'] as String?,
      wakeWord: json['wake_word'] as String,
      waveForms: json['wave_forms'] as String?,
      isSynced: (json['is_synced'] as String) == 'true',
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
    'recording_url': recordingUrl,
    'wake_word': wakeWord,
    'wave_forms': waveForms,
    'last_modified_at': lastModifiedAt.toIso8601String(),
  };

  factory EvidenceModel.fromFirestore(String id, Map<String, dynamic> doc) {
    return EvidenceModel(
      evidenceId: id,
      userId: doc['user_id'] as String,
      profileId: doc['profile_id'] as String,
      recordingPath: null,
      recordingUrl: doc['recording_url'] as String?,
      wakeWord: doc['wake_word'] as String,
      waveForms: doc['wave_forms'] as String?,
      isSynced: true,
      lastModifiedAt: DateTime.parse(doc['last_modified_at'] as String),
      syncError: null,
    );
  }

  // ---- Entity Conversion ----
  Either<Failure, EvidenceEntity> toEntitySafe() {
    final err = validate();
    if (err != null) return Left(err);

    return Right(
      EvidenceEntity(
        evidenceId: evidenceId,
        userId: userId,
        profileId: profileId,
        recordingPath: recordingPath,
        recordingUrl: recordingUrl,
        wakeWord: wakeWord,
        waveForms: waveForms,
        isSynced: isSynced,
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

  EvidenceModel copyWith({
    String? evidenceId,
    String? userId,
    String? profileId,
    String? recordingPath,
    String? recordingUrl,
    String? wakeWord,
    String? waveForms,
    bool? isSynced,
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
    return EvidenceModel(
      evidenceId: evidenceId ?? this.evidenceId,
      userId: userId ?? this.userId,
      profileId: profileId ?? this.profileId,
      recordingPath: recordingPath ?? this.recordingPath,
      recordingUrl: recordingUrl ?? this.recordingUrl,
      wakeWord: wakeWord ?? this.wakeWord,
      waveForms: waveForms ?? this.waveForms,
      isSynced: isSynced ?? this.isSynced,
      lastModifiedAt: lastModifiedAt ?? this.lastModifiedAt,
      syncError: syncError ?? this.syncError,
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
