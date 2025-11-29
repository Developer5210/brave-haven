// lib/features/wake_words/domain/usecases/local/mark_wake_words_synced_usecase.dart

import 'package:app/core/usecases/usecase.dart';

import '../../../../../core/errors/failures.dart';
import '../../repositories/wake_word_local_repository.dart';

class MarkWakeWordsSyncedUseCase implements MyUseCase<Failure?, dynamic> {
  final WakeWordLocalRepository repository;

  MarkWakeWordsSyncedUseCase(this.repository);

  @override
  Future<Failure?> call({required dynamic param}) {
    return repository.markAllSynced();
  }
}
