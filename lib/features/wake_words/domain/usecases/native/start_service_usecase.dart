// lib/features/wake_words/domain/usecases/native/start_service_usecase.dart

import 'package:app/core/usecases/usecase.dart';

import '../../../../../core/errors/failures.dart';
import '../../../data/models/service_config_model.dart';
import '../../repositories/wake_word_native_repository.dart';

class StartServiceUseCase implements MyUseCase<Failure?, ServiceConfigModel> {
  final WakeWordNativeRepository repository;

  StartServiceUseCase(this.repository);

  @override
  Future<Failure?> call({required ServiceConfigModel param}) {
    return repository.startService(param);
  }
}
