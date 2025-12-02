// lib/features/trusted_contacts/domain/entities/trusted_contact_entity.dart

/// Domain entity representing a trusted contact
/// This is the core business model with all required fields
class TrustedContactEntity {
  final String contactId;
  final String userId;
  final String name;
  final String phone;
  final ContactType contactType;
  final bool shareLiveLocation;
  final bool shareInterestProfile;
  final String sosMessage;
  final bool shareable;
  final bool isSynced;
  final DateTime lastModifiedAt;
  final String? syncError;

  const TrustedContactEntity({
    required this.contactId,
    required this.userId,
    required this.name,
    required this.phone,
    required this.contactType,
    required this.shareLiveLocation,
    required this.shareInterestProfile,
    required this.sosMessage,
    required this.shareable,
    required this.isSynced,
    required this.lastModifiedAt,
    this.syncError,
  });

  /// Creates a copy with updated fields
  TrustedContactEntity copyWith({
    String? contactId,
    String? userId,
    String? name,
    String? phone,
    ContactType? contactType,
    bool? shareLiveLocation,
    bool? shareInterestProfile,
    String? sosMessage,
    bool? shareable,
    bool? isSynced,
    DateTime? lastModifiedAt,
    String? syncError,
  }) {
    return TrustedContactEntity(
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
}

/// Enum for contact communication channel types
enum ContactType {
  sms('sms'),
  whatsapp('whatsapp'),
  both('both');

  final String value;

  const ContactType(this.value);

  static ContactType fromString(String? value) {
    switch (value?.toLowerCase().trim()) {
      case 'whatsapp':
        return ContactType.whatsapp;
      case 'both':
        return ContactType.both;
      case 'sms':
      default:
        return ContactType.sms;
    }
  }

  @override
  String toString() => value;
}
