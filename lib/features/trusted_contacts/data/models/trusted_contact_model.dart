// lib/features/trusted_contacts/data/models/trusted_contact_model.dart

import 'package:dartz/dartz.dart';

import '../../../../core/errors/error.dart';
import '../../domain/entities/trusted_contact_entity.dart';

/// Data model for trusted contacts with JSON serialization
class TrustedContactModel {
  final String? contactId;
  final String? userId;
  final String? name;
  final String? phone;
  final String? contactType;
  final bool? shareLiveLocation;
  final bool? shareInterestProfile;
  final String? sosMessage;
  final bool? shareable;
  final bool? isSynced;
  final DateTime? lastModifiedAt;
  final String? syncError;

  const TrustedContactModel({
    this.contactId,
    this.userId,
    this.name,
    this.phone,
    this.contactType,
    this.shareLiveLocation,
    this.shareInterestProfile,
    this.sosMessage,
    this.shareable,
    this.isSynced,
    this.lastModifiedAt,
    this.syncError,
  });

  // ==================== Validation ====================

  MyError? validate() {
    final errors = <String>[];

    if (contactId?.isEmpty ?? true) errors.add('Contact ID is required');
    if (userId?.isEmpty ?? true) errors.add('User ID is required');
    if (name?.trim().isEmpty ?? true) errors.add('Name is required');
    if (phone?.trim().isEmpty ?? true) errors.add('Phone is required');
    if (sosMessage?.trim().isEmpty ?? true)
      errors.add('SOS message is required');
    if (isSynced == null) errors.add('Sync status is required');
    if (shareable == null) errors.add('Shareable status is required');
    if (lastModifiedAt == null) errors.add('Date is required');

    final normalizedType = _normalizeContactType(contactType);
    if (!_allowedTypes.contains(normalizedType)) {
      errors.add('Contact type must be sms, whatsapp, or both');
    }

    // Validate SOS message length
    final trimmedSosMessage = sosMessage?.trim() ?? '';
    if (trimmedSosMessage.isNotEmpty && trimmedSosMessage.length < 10) {
      errors.add('SOS message must be at least 10 characters');
    }
    if (trimmedSosMessage.length > 500) {
      errors.add('SOS message must not exceed 500 characters');
    }

    return errors.isEmpty ? null : MyError(errors.join('; '));
  }

  // ==================== Conversions ====================

  /// Converts model to entity with validation
  Either<MyError, TrustedContactEntity> toEntity() {
    final error = validate();
    if (error != null) return Left(error);

    return Right(
      TrustedContactEntity(
        contactId: contactId!,
        userId: userId!,
        name: name!,
        phone: phone!,
        contactType: ContactType.fromString(contactType),
        shareLiveLocation: shareLiveLocation ?? false,
        shareInterestProfile: shareInterestProfile ?? false,
        sosMessage: sosMessage!,
        shareable: shareable ?? true,
        isSynced: isSynced!,
        lastModifiedAt: lastModifiedAt!,
        syncError: syncError,
      ),
    );
  }

  /// Creates model from entity
  factory TrustedContactModel.fromEntity(TrustedContactEntity entity) {
    return TrustedContactModel(
      contactId: entity.contactId,
      userId: entity.userId,
      name: entity.name,
      phone: entity.phone,
      contactType: entity.contactType.value,
      shareLiveLocation: entity.shareLiveLocation,
      shareInterestProfile: entity.shareInterestProfile,
      sosMessage: entity.sosMessage,
      shareable: entity.shareable,
      isSynced: entity.isSynced,
      lastModifiedAt: entity.lastModifiedAt,
      syncError: entity.syncError,
    );
  }

  /// Creates model from JSON (database/API)
  factory TrustedContactModel.fromJson(Map<String, dynamic> json) {
    return TrustedContactModel(
      contactId: json['contact_id'] as String?,
      userId: json['user_id'] as String?,
      name: json['name'] as String?,
      phone: json['phone'] as String?,
      contactType: json['contact_type'] as String?,
      shareLiveLocation: _parseBool(json['share_live_location']),
      shareInterestProfile: _parseBool(json['share_interest_profile']),
      sosMessage: json['sos_message'] as String?,
      shareable: _parseBool(json['shareable']),
      isSynced: _parseBool(json['is_synced']),
      lastModifiedAt: _parseDateTime(json['last_modified_at']),
      syncError: json['sync_error'] as String?,
    );
  }

  /// Converts model to JSON (database/API)
  Map<String, dynamic> toJson() {
    return {
      'contact_id': contactId,
      'user_id': userId,
      'name': name,
      'phone': phone,
      'contact_type': _normalizeContactType(contactType),
      'share_live_location': _boolToString(shareLiveLocation),
      'share_interest_profile': _boolToString(shareInterestProfile),
      'sos_message': sosMessage,
      'shareable': _boolToString(shareable),
      'is_synced': _boolToString(isSynced),
      'last_modified_at': (lastModifiedAt ?? DateTime.now()).toIso8601String(),
      'sync_error': syncError,
    };
  }

  /// Creates a copy with updated fields
  TrustedContactModel copyWith({
    String? contactId,
    String? userId,
    String? name,
    String? phone,
    String? contactType,
    bool? shareLiveLocation,
    bool? shareInterestProfile,
    String? sosMessage,
    bool? shareable,
    bool? isSynced,
    DateTime? lastModifiedAt,
    String? syncError,
  }) {
    return TrustedContactModel(
      contactId: contactId ?? this.contactId,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      contactType: contactType ?? this.contactType,
      shareLiveLocation: shareLiveLocation ?? this.shareLiveLocation,
      shareInterestProfile: shareInterestProfile ?? this.shareInterestProfile,
      sosMessage: sosMessage ?? this.sosMessage,
      shareable: shareable ?? this.shareable,
      isSynced: isSynced ?? this.isSynced,
      lastModifiedAt: lastModifiedAt ?? this.lastModifiedAt,
      syncError: syncError ?? this.syncError,
    );
  }

  // ==================== Helper Methods ====================

  static const _allowedTypes = {'sms', 'whatsapp', 'both'};

  static String _normalizeContactType(String? value) {
    final normalized = (value ?? 'sms').trim().toLowerCase();
    return _allowedTypes.contains(normalized) ? normalized : 'sms';
  }

  static String _boolToString(bool? value) =>
      (value ?? false) ? 'true' : 'false';

  static bool _parseBool(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) {
      final normalized = value.trim().toLowerCase();
      return normalized == 'true' || normalized == '1' || normalized == 'yes';
    }
    return false;
  }

  static DateTime? _parseDateTime(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    if (value is int)
      return DateTime.fromMillisecondsSinceEpoch(value, isUtc: true);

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
}
