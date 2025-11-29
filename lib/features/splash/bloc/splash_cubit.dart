
import 'package:app/features/splash/bloc/splash_state.dart' show SplashState, SplashInitial, SplashNavigateToNotes;
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/service_locator.dart';

class SplashCubit extends Cubit<SplashState> {
  SplashCubit() : super(SplashInitial()) {
    _startSplash();
  }

  Future<void> _startSplash() async {
    // 1. Setup DI (GetIt, etc.)
    setupServiceLocator();

    // 2. Wait 3 seconds
    await Future.delayed(const Duration(seconds: 3));

    // 3. Emit navigation command
    emit(SplashNavigateToNotes());
  }
}
