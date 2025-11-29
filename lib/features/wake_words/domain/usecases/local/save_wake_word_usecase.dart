// lib/features/wake_words/domain/usecases/local/save_wake_word_usecase.dart

import 'package:app/core/usecases/usecase.dart';

import '../../../../../core/errors/failures.dart';
import '../../../data/models/wake_word_model.dart';
import '../../repositories/wake_word_local_repository.dart';

class SaveWakeWordUseCase implements MyUseCase<Failure?, WakeWordModel> {
  final WakeWordLocalRepository repository;

  SaveWakeWordUseCase(this.repository);

  @override
  Future<Failure?> call({required WakeWordModel param}) {
    return repository.save(param);
  }
}
