import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/service_locator.dart';
import '../../../interest_profiles/domain/entities/interest_profile_entity.dart';
import '../../../interest_profiles/domain/usecases/interest_profile_usecases.dart';

part 'interest_profiles_state.dart';

class InterestProfilesCubit extends Cubit<InterestProfilesState> {
  InterestProfilesCubit() : super(InterestProfilesInitial());

  Future<void> loadProfiles() async {
    emit(InterestProfilesLoading());

    final either = await sl<GetAllInterestProfilesUseCase>().call(param: null);

    either.fold(
      (error) => emit(InterestProfilesError(error.message)),
      (profiles) => emit(InterestProfilesLoaded(profiles)),
    );
  }
}
