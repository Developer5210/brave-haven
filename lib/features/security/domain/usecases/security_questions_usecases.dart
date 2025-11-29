// lib/features/security/domain/usecases/security_questions_usecases.dart
import '../../../../core/errors/error.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/security_questions_repository.dart';

class SaveSecurityQuestionsUseCase
    implements MyUseCase<MyError?, List<Map<String, String>>> {
  final SecurityQuestionsRepository _repository;

  SaveSecurityQuestionsUseCase(this._repository);

  @override
  Future<MyError?> call({required List<Map<String, String>> param}) async {
    return _repository.saveSecurityQuestions(param);
  }
}

class GetSecurityQuestionsUseCase
    implements MyUseCase<List<Map<String, String>>?, void> {
  final SecurityQuestionsRepository _repository;

  GetSecurityQuestionsUseCase(this._repository);

  @override
  Future<List<Map<String, String>>?> call({required void param}) async {
    return _repository.getSecurityQuestions();
  }
}

class AreSecurityQuestionsExistUseCase implements MyUseCase<bool, void> {
  final SecurityQuestionsRepository _repository;

  AreSecurityQuestionsExistUseCase(this._repository);

  @override
  Future<bool> call({required void param}) async {
    return _repository.areSecurityQuestionsExist();
  }
}

class DeleteSecurityQuestionsUseCase implements MyUseCase<MyError?, void> {
  final SecurityQuestionsRepository _repository;

  DeleteSecurityQuestionsUseCase(this._repository);

  @override
  Future<MyError?> call({required void param}) async {
    return _repository.deleteSecurityQuestions();
  }
}
