// lib/features/wake_words/domain/usecases/evidence_and_sos/delete_evidence_usecase.dart

import 'package:app/core/usecases/usecase.dart';

import '../../../../../core/errors/failures.dart';
import '../../repositories/evidence_and_sos_repository.dart';

class DeleteEvidenceUseCase implements MyUseCase<Failure?, String> {
  final EvidenceAndSosRepository repository;

  DeleteEvidenceUseCase(this.repository);

  @override
  Future<Failure?> call({required String param}) {
    return repository.deleteEvidence(param);
  }
}
