// lib/features/wake_words/domain/usecases/native/stop_service_usecase.dart

import 'package:app/core/usecases/usecase.dart';

import '../../../../../core/errors/failures.dart';
import '../../repositories/wake_word_native_repository.dart';

class StopServiceUseCase implements MyUseCase<Failure?, dynamic> {
  final WakeWordNativeRepository repository;

  StopServiceUseCase(this.repository);

  @override
  Future<Failure?> call({required dynamic param}) {
    return repository.stopService();
  }
}
