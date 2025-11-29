// lib/features/wake_words/domain/usecases/native/check_model_ready_usecase.dart

import 'package:app/core/usecases/usecase.dart';

import '../../repositories/wake_word_native_repository.dart';

class CheckModelReadyUseCase implements MyUseCase<bool, dynamic> {
  final WakeWordNativeRepository repository;

  CheckModelReadyUseCase(this.repository);

  @override
  Future<bool> call({required dynamic param}) {
    return repository.isModelReady();
  }
}
