// lib/features/security/data/repositories/security_questions_repository_impl.dart
import '../../../../core/errors/error.dart';
import '../../domain/repositories/security_questions_repository.dart';
import '../datasources/security_questions_local_datasource.dart';

class SecurityQuestionsRepositoryImpl implements SecurityQuestionsRepository {
  final SecurityQuestionsLocalDatasource _datasource;

  SecurityQuestionsRepositoryImpl(this._datasource);

  @override
  Future<MyError?> saveSecurityQuestions(
    List<Map<String, String>> questionsAndAnswers,
  ) {
    return _datasource.saveSecurityQuestions(questionsAndAnswers);
  }

  @override
  Future<List<Map<String, String>>?> getSecurityQuestions() {
    return _datasource.getSecurityQuestions();
  }

  @override
  Future<bool> areSecurityQuestionsExist() {
    return _datasource.areSecurityQuestionsExist();
  }

  @override
  Future<MyError?> deleteSecurityQuestions() {
    return _datasource.deleteSecurityQuestions();
  }
}
