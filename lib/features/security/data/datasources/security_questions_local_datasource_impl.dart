// lib/features/security/data/datasources/security_questions_local_datasource_impl.dart
import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../../core/errors/error.dart';
import 'security_questions_local_datasource.dart';

class SecurityQuestionsLocalDatasourceImpl
    implements SecurityQuestionsLocalDatasource {
  final FlutterSecureStorage _storage;

  static const String _securityQuestionsKey = 'security_questions';

  SecurityQuestionsLocalDatasourceImpl(this._storage);

  @override
  Future<MyError?> saveSecurityQuestions(
    List<Map<String, String>> questionsAndAnswers,
  ) async {
    try {
      final jsonString = jsonEncode(questionsAndAnswers);
      await _storage.write(key: _securityQuestionsKey, value: jsonString);
      return null;
    } catch (e) {
      return MyError(e.toString());
    }
  }

  @override
  Future<List<Map<String, String>>?> getSecurityQuestions() async {
    try {
      final jsonString = await _storage.read(key: _securityQuestionsKey);
      if (jsonString == null) return null;

      final List<dynamic> decoded = jsonDecode(jsonString);
      return decoded.map((e) => Map<String, String>.from(e)).toList();
    } catch (e) {
      return null;
    }
  }

  @override
  Future<bool> areSecurityQuestionsExist() async {
    try {
      final questions = await _storage.read(key: _securityQuestionsKey);
      return questions != null;
    } catch (e) {
      return false;
    }
  }

  @override
  Future<MyError?> deleteSecurityQuestions() async {
    try {
      await _storage.delete(key: _securityQuestionsKey);
      return null;
    } catch (e) {
      return MyError(e.toString());
    }
  }
}
