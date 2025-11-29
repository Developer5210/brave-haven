// lib/features/interest_profile/domain/entities/social_link_entity.dart

/// Domain entity representing a social media link
class SocialLinkEntity {
  final String name;
  final String link;

  const SocialLinkEntity({required this.name, required this.link});

  /// Create a copy with modified fields
  SocialLinkEntity copyWith({String? name, String? link}) {
    return SocialLinkEntity(name: name ?? this.name, link: link ?? this.link);
  }
}
