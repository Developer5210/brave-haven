// lib/features/interest_profile/presentation/bloc/interest_profile_cubit.dart
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/interest_profile_entity.dart';
import '../../domain/usecases/interest_profile_usecases.dart';
import 'interest_profile_state.dart';

class InterestProfileCubit extends Cubit<InterestProfileState> {
  final GetAllInterestProfilesUseCase _getAllProfilesUseCase;
  final SaveInterestProfileUseCase _saveProfileUseCase;
  final UpdateInterestProfileUseCase _updateProfileUseCase;
  final DeleteInterestProfileUseCase _deleteProfileUseCase;

  InterestProfileCubit({
    required GetAllInterestProfilesUseCase getAllProfilesUseCase,
    required SaveInterestProfileUseCase saveProfileUseCase,
    required UpdateInterestProfileUseCase updateProfileUseCase,
    required DeleteInterestProfileUseCase deleteProfileUseCase,
  }) : _getAllProfilesUseCase = getAllProfilesUseCase,
       _saveProfileUseCase = saveProfileUseCase,
       _updateProfileUseCase = updateProfileUseCase,
       _deleteProfileUseCase = deleteProfileUseCase,
       super(InterestProfileInitial());

  Future<void> loadProfiles() async {
    emit(InterestProfileLoading());

    final result = await _getAllProfilesUseCase.call(param: null);

    result.fold(
      (error) => emit(InterestProfileError(error.message)),
      (profiles) => emit(InterestProfileLoaded(profiles)),
    );
  }

  Future<void> saveProfile(InterestProfileEntity profile) async {
    emit(InterestProfileSaving());

    final result = await _saveProfileUseCase.call(param: profile);

    result.fold((error) => emit(InterestProfileError(error.message)), (
      _,
    ) async {
      emit(InterestProfileSaved('Profile created successfully'));
      await loadProfiles();
    });
  }

  Future<void> updateProfile(InterestProfileEntity profile) async {
    emit(InterestProfileSaving());

    final result = await _updateProfileUseCase.call(param: profile);

    result.fold((error) => emit(InterestProfileError(error.message)), (
      _,
    ) async {
      emit(InterestProfileSaved('Profile updated successfully'));
      await loadProfiles();
    });
  }

  Future<void> deleteProfile(String profileId) async {
    emit(InterestProfileDeleting());

    final result = await _deleteProfileUseCase.call(param: profileId);

    result.fold((error) => emit(InterestProfileError(error.message)), (
      _,
    ) async {
      emit(InterestProfileDeleted('Profile deleted successfully'));
      await loadProfiles();
    });
  }
}
