// lib/features/interest_profile/data/models/social_link_model.dart

import '../../domain/entities/social_link_entity.dart';

/// Data model for social media links
class SocialLinkModel {
  final String? name;
  final String? link;

  const SocialLinkModel({this.name, this.link});

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {'name': name, 'link': link};
  }

  /// Convert from JSON
  factory SocialLinkModel.fromJson(Map<String, dynamic> json) {
    return SocialLinkModel(
      name: json['name'] as String?,
      link: json['link'] as String?,
    );
  }

  /// Convert from domain entity
  factory SocialLinkModel.fromEntity(SocialLinkEntity entity) {
    return SocialLinkModel(name: entity.name, link: entity.link);
  }

  /// Convert to domain entity (nullable if invalid)
  SocialLinkEntity? toEntity() {
    if (name == null || link == null) return null;
    return SocialLinkEntity(name: name!, link: link!);
  }
}
