// lib/features/ai_module/data/datasources/ai_firebase_datasource.dart

import 'package:cloud_functions/cloud_functions.dart';

import '../../domain/entities/analytics_summary_entity.dart';
import '../models/analytics_summary_model.dart';
import '../models/gpt_analysis_model.dart';

abstract class AiFirebaseDatasource {
  Future<GptAnalysisModel> analyzeMessage({
    required String text,
    required String interestProfileId,
    required String profileName,
    required List<String> redFlags,
    required List<String> greenFlags,
    required List<Map<String, dynamic>> conversationHistory,
  });

  Future<AnalyticsSummaryModel> generateAnalyticsSummary({
    required String interestProfileId,
    required String profileName,
    required List<String> redFlags,
    required List<String> greenFlags,
    required TimeFilter timeFilter,
    required List<Map<String, dynamic>> messages,
  });
}

class AiFirebaseDatasourceImpl implements AiFirebaseDatasource {
  final FirebaseFunctions _functions;

  AiFirebaseDatasourceImpl({FirebaseFunctions? functions})
    : _functions = functions ?? FirebaseFunctions.instance;

  @override
  Future<GptAnalysisModel> analyzeMessage({
    required String text,
    required String interestProfileId,
    required String profileName,
    required List<String> redFlags,
    required List<String> greenFlags,
    required List<Map<String, dynamic>> conversationHistory,
  }) async {
    try {
      // Validate input
      if (text.trim().isEmpty) {
        throw Exception('Text cannot be empty');
      }

      if (text.length < 3) {
        throw Exception('Text is too short (minimum 3 characters)');
      }

      if (text.length > 50000) {
        throw Exception('Text exceeds maximum length (50,000 characters)');
      }

      // Limit conversation history to last 1000 messages
      final limitedHistory = conversationHistory.length > 1000
          ? conversationHistory.sublist(conversationHistory.length - 1000)
          : conversationHistory;

      // Call Firebase Function with ALL data from Flutter
      final callable = _functions.httpsCallable('analyzeMessageWithGPT');

      final result = await callable.call({
        'text': text,
        'interestProfileId': interestProfileId,
        'profileName': profileName,
        'redFlags': redFlags,
        'greenFlags': greenFlags,
        'conversationHistory': limitedHistory,
      });

      // ✅ FIX: Proper type casting with explicit conversion
      final data = _convertToStringMap(result.data);

      if (data['success'] != true) {
        throw Exception('Analysis failed: ${data['error'] ?? 'Unknown error'}');
      }

      final analysis = _convertToStringMap(data['analysis']);
      return GptAnalysisModel.fromJson(analysis);
    } on FirebaseFunctionsException catch (e) {
      throw _handleFirebaseError(e);
    } catch (e) {
      print('❌ analyzeMessage error: $e');
      throw Exception('Failed to analyze message: $e');
    }
  }

  @override
  Future<AnalyticsSummaryModel> generateAnalyticsSummary({
    required String interestProfileId,
    required String profileName,
    required List<String> redFlags,
    required List<String> greenFlags,
    required TimeFilter timeFilter,
    required List<Map<String, dynamic>> messages,
  }) async {
    try {
      // Limit messages to last 1000
      final limitedMessages = messages.length > 1000
          ? messages.sublist(messages.length - 1000)
          : messages;

      // Call Firebase Function with ALL data from Flutter
      final callable = _functions.httpsCallable('generateAnalyticsSummary');

      final result = await callable.call({
        'interestProfileId': interestProfileId,
        'profileName': profileName,
        'redFlags': redFlags,
        'greenFlags': greenFlags,
        'timeFilter': timeFilter.name,
        'messages': limitedMessages,
      });

      // ✅ FIX: Proper type casting with explicit conversion
      final data = _convertToStringMap(result.data);

      if (data['success'] != true) {
        throw Exception(
          'Summary generation failed: ${data['error'] ?? 'Unknown error'}',
        );
      }

      return AnalyticsSummaryModel.fromFirebaseResponse(
        data,
        interestProfileId,
        timeFilter,
      );
    } on FirebaseFunctionsException catch (e) {
      throw _handleFirebaseError(e);
    } catch (e) {
      print('❌ generateAnalyticsSummary error: $e');
      throw Exception('Failed to generate analytics summary: $e');
    }
  }

  // ✅ NEW: Helper method to safely convert Object? to Map<String, dynamic>
  Map<String, dynamic> _convertToStringMap(dynamic data) {
    if (data == null) {
      return {};
    }

    if (data is Map<String, dynamic>) {
      return data;
    }

    if (data is Map) {
      // Convert Map<Object?, Object?> to Map<String, dynamic>
      return Map<String, dynamic>.from(
        data.map((key, value) => MapEntry(key.toString(), value)),
      );
    }

    throw Exception('Invalid data type: ${data.runtimeType}');
  }

  /// Handle Firebase Functions errors with user-friendly messages
  Exception _handleFirebaseError(FirebaseFunctionsException e) {
    print('❌ Firebase Functions Error: ${e.code} - ${e.message}');

    switch (e.code) {
      case 'invalid-argument':
        return Exception(e.message ?? 'Invalid input provided');

      case 'unauthenticated':
        return Exception('Please sign in to continue');

      case 'unavailable':
        return Exception(
          'AI service is temporarily unavailable. Please try again.',
        );

      case 'deadline-exceeded':
        return Exception('Request timed out. Please try again.');

      case 'internal':
        return Exception('An error occurred. Please try again later.');

      default:
        return Exception(e.message ?? 'An unexpected error occurred');
    }
  }
}
