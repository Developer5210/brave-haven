import '../../../interest_profiles/domain/entities/interest_profile_entity.dart';

abstract class JournalsState {
  const JournalsState();
}

class JournalsInitial extends JournalsState {}

class JournalsLoading extends JournalsState {}

class JournalsLoaded extends JournalsState {
  final List<InterestProfileEntity> profiles;

  const JournalsLoaded(this.profiles);
}

class JournalsError extends JournalsState {
  final String message;

  const JournalsError(this.message);
}
