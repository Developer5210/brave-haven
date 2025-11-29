// lib/features/wake_words/domain/usecases/evidence_and_sos/save_recording_usecase.dart

import 'package:app/core/usecases/usecase.dart';

import '../../../../../core/errors/failures.dart';
import '../../repositories/evidence_and_sos_repository.dart';

class SaveRecordingUseCase implements MyUseCase<Failure?, NoParams> {
  final EvidenceAndSosRepository repository;

  SaveRecordingUseCase(this.repository);

  @override
  Future<Failure?> call({required NoParams param}) {
    return repository.stopAndSaveRecording();
  }
}
