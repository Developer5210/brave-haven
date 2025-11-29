// lib/features/security/domain/repositories/security_questions_repository.dart
import '../../../../core/errors/error.dart';

abstract class SecurityQuestionsRepository {
  Future<MyError?> saveSecurityQuestions(
    List<Map<String, String>> questionsAndAnswers,
  );

  Future<List<Map<String, String>>?> getSecurityQuestions();

  Future<bool> areSecurityQuestionsExist();

  Future<MyError?> deleteSecurityQuestions();
}
