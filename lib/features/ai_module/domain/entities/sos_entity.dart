// lib/features/wake_words/domain/entities/sos_entity.dart

import '../../data/models/sos_recipient_model.dart';

class SosEntity {
  final String sosId;
  final String userId;
  final String profileId;
  final String wakeWord;
  final List<SosRecipientModel> recipients; // ⭐ Changed
  final double locationLat;
  final double locationLng;
  final String? locationAddress;
  final bool isSynced;
  final bool delivered;
  final DateTime lastModifiedAt;
  final String? syncError;

  // Profile fields
  final String? profileName;
  final String? profileEmail;
  final String? profilePhone;
  final String? profileGender;
  final String? profileImageUrl;
  final String? profileImageLocalPath;
  final String? profileAddress;

  const SosEntity({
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
  });
}
