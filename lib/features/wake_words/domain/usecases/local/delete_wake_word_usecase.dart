// lib/features/wake_words/domain/usecases/local/delete_wake_word_usecase.dart

import 'package:app/core/usecases/usecase.dart';

import '../../../../../core/errors/failures.dart';
import '../../repositories/wake_word_local_repository.dart';

class DeleteWakeWordUseCase implements MyUseCase<Failure?, String> {
  final WakeWordLocalRepository repository;

  DeleteWakeWordUseCase(this.repository);

  @override
  Future<Failure?> call({required String param}) {
    return repository.delete(param);
  }
}
