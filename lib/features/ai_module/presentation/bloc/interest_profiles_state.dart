part of 'interest_profiles_cubit.dart';

abstract class InterestProfilesState {
  const InterestProfilesState();
}

class InterestProfilesInitial extends InterestProfilesState {}

class InterestProfilesLoading extends InterestProfilesState {}

class InterestProfilesLoaded extends InterestProfilesState {
  final List<InterestProfileEntity> profiles;

  const InterestProfilesLoaded(this.profiles);
}

class InterestProfilesError extends InterestProfilesState {
  final String message;

  const InterestProfilesError(this.message);
}
