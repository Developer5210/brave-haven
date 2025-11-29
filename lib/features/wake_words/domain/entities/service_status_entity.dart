// lib/features/wake_words/domain/entities/service_status_entity.dart

class ServiceStatusEntity {
  final bool running;
  final int ttlMinutes;
  final int endsAt;
  final String profileId;
  final String profileName;

  const ServiceStatusEntity({
    required this.running,
    required this.ttlMinutes,
    required this.endsAt,
    required this.profileId,
    required this.profileName,
  });
}
