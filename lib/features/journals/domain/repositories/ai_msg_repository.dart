import 'package:app/features/journals/data/models/jnl_model.dart';

import '../../../../core/errors/error.dart';

class MyAiMessageRepoModel {
  final MyAiMessageModel model;
  final MyError? error;

  MyAiMessageRepoModel({required this.model, required this.error});
}

abstract class AiMessageFunctionRepository {
  Future<MyAiMessageRepoModel> analyzeText(
    String text,
    String interestProfileId,
  );

  Future<MyAiMessageRepoModel> analyzeAudio(
    String tempVoicePath,
    String interestProfileId,
  );
}
