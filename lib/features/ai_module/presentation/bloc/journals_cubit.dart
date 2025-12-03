import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/service_locator.dart';
import '../../../interest_profiles/domain/usecases/interest_profile_usecases.dart';
import 'journals_state.dart';

class journalsCubit extends Cubit<JournalsState> {
  journalsCubit() : super(JournalsInitial());

  Future<void> loadProfiles() async {
    emit(JournalsLoading());

    final either = await sl<GetAllInterestProfilesUseCase>().call(param: null);

    either.fold(
      (error) => emit(JournalsError(error.message)),
      (profiles) => emit(JournalsLoaded(profiles)),
    );
  }
}
