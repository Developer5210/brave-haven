// lib/features/wake_words/domain/entities/evidence_entity.dart

class EvidenceEntity {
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

  const EvidenceEntity({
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
  });

  /// Determines if audio can be played
  bool get canPlay => recordingPath != null || recordingUrl != null;

  /// Determines if download is needed
  bool get needsDownload => recordingPath == null && recordingUrl != null;

  /// Determines if file is available locally
  bool get isLocallyAvailable => recordingPath != null;

  EvidenceEntity copyWith({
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
    String? profileAddress,
  }) {
    return EvidenceEntity(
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
      profileAddress: profileAddress ?? this.profileAddress,
    );
  }
}
