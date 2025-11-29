// lib/features/security/data/datasources/security_questions_local_datasource.dart
import '../../../../core/errors/error.dart';

abstract class SecurityQuestionsLocalDatasource {
  Future<MyError?> saveSecurityQuestions(
    List<Map<String, String>> questionsAndAnswers,
  );

  Future<List<Map<String, String>>?> getSecurityQuestions();

  Future<bool> areSecurityQuestionsExist();

  Future<MyError?> deleteSecurityQuestions();
}
