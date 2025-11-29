// lib/features/interest_profile/presentation/bloc/interest_profile_state.dart
import '../../domain/entities/interest_profile_entity.dart';

abstract class InterestProfileState {}

class InterestProfileInitial extends InterestProfileState {}

class InterestProfileLoading extends InterestProfileState {}

class InterestProfileLoaded extends InterestProfileState {
  final List<InterestProfileEntity> profiles;

  InterestProfileLoaded(this.profiles);
}

class InterestProfileError extends InterestProfileState {
  final String message;

  InterestProfileError(this.message);
}

class InterestProfileSaving extends InterestProfileState {}

class InterestProfileSaved extends InterestProfileState {
  final String message;

  InterestProfileSaved(this.message);
}

class InterestProfileDeleting extends InterestProfileState {}

class InterestProfileDeleted extends InterestProfileState {
  final String message;

  InterestProfileDeleted(this.message);
}
