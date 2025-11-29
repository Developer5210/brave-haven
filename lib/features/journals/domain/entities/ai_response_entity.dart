class MyAiMsgEmotionEntity {
  final double anger,
      anticipation,
      disgust,
      fear,
      joy,
      love,
      optimism,
      pessimism,
      sadness,
      surprise,
      trust;

  MyAiMsgEmotionEntity({
    required this.anger,
    required this.anticipation,
    required this.disgust,
    required this.fear,
    required this.joy,
    required this.love,
    required this.optimism,
    required this.pessimism,
    required this.sadness,
    required this.surprise,
    required this.trust,
  });
}

class MyAiMsgSentimentEntity {
  final double negative, neutral, positive;

  MyAiMsgSentimentEntity({
    required this.negative,
    required this.neutral,
    required this.positive,
  });
}

class MyAiMsgToneEntity {
  final double anger, disgust, fear, joy, neutral, sadness, surprise;

  MyAiMsgToneEntity({
    required this.anger,
    required this.disgust,
    required this.fear,
    required this.joy,
    required this.neutral,
    required this.sadness,
    required this.surprise,
  });
}

class MyAiMsgToxicityEntity {
  final double toxic, severeToxic, obscene, threat, insult, identityHate;

  MyAiMsgToxicityEntity({
    required this.toxic,
    required this.severeToxic,
    required this.obscene,
    required this.threat,
    required this.insult,
    required this.identityHate,
  });
}

class MyAiMsgRawAnalysisEntity {
  final MyAiMsgEmotionEntity emotion;
  final MyAiMsgSentimentEntity sentiment;
  final MyAiMsgToneEntity tone;
  final MyAiMsgToxicityEntity toxicity;

  MyAiMsgRawAnalysisEntity({
    required this.emotion,
    required this.sentiment,
    required this.tone,
    required this.toxicity,
  });
}

class MyAiMsgOverallEntity {
  final double sentimentOverall,
      toneOverall,
      emotionOverall,
      toxicityOverall,
      finalOverall;

  MyAiMsgOverallEntity({
    required this.sentimentOverall,
    required this.toneOverall,
    required this.emotionOverall,
    required this.toxicityOverall,
    required this.finalOverall,
  });
}

class MyAiMsgResponseEntity {
  final MyAiMsgRawAnalysisEntity rawAnalysis;
  final MyAiMsgOverallEntity overallAnalysis;
  final double customFlagsAnalysis;
  final String? transcription;

  MyAiMsgResponseEntity({
    required this.rawAnalysis,
    required this.overallAnalysis,
    required this.customFlagsAnalysis,
    this.transcription,
  });
}
