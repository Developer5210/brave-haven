import 'package:dartz/dartz.dart';

import '../../../../core/errors/error.dart';
import '../../domain/entities/ai_response_entity.dart';

MyError _error(String key) => MyError('$key value is null');

/// -------- Emotion --------
class MyAiMsgEmotionModel {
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

  MyAiMsgEmotionModel({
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

  static Either<MyError, MyAiMsgEmotionModel> fromJson(
    Map<String, dynamic> json,
  ) {
    double? anger = double.tryParse(json['anger'].toString());
    if (anger == null) return Left(_error('anger'));

    double? anticipation = double.tryParse(json['anticipation'].toString());
    if (anticipation == null) return Left(_error('anticipation'));

    double? disgust = double.tryParse(json['disgust'].toString());
    if (disgust == null) return Left(_error('disgust'));

    double? fear = double.tryParse(json['fear'].toString());
    if (fear == null) return Left(_error('fear'));

    double? joy = double.tryParse(json['joy'].toString());
    if (joy == null) return Left(_error('joy'));

    double? love = double.tryParse(json['love'].toString());
    if (love == null) return Left(_error('love'));

    double? optimism = double.tryParse(json['optimism'].toString());
    if (optimism == null) return Left(_error('optimism'));

    double? pessimism = double.tryParse(json['pessimism'].toString());
    if (pessimism == null) return Left(_error('pessimism'));

    double? sadness = double.tryParse(json['sadness'].toString());
    if (sadness == null) return Left(_error('sadness'));

    double? surprise = double.tryParse(json['surprise'].toString());
    if (surprise == null) return Left(_error('surprise'));

    double? trust = double.tryParse(json['trust'].toString());
    if (trust == null) return Left(_error('trust'));

    return Right(
      MyAiMsgEmotionModel(
        anger: anger,
        anticipation: anticipation,
        disgust: disgust,
        fear: fear,
        joy: joy,
        love: love,
        optimism: optimism,
        pessimism: pessimism,
        sadness: sadness,
        surprise: surprise,
        trust: trust,
      ),
    );
  }

  static MyAiMsgEmotionModel fromEntity(MyAiMsgEmotionEntity e) =>
      MyAiMsgEmotionModel(
        anger: e.anger,
        anticipation: e.anticipation,
        disgust: e.disgust,
        fear: e.fear,
        joy: e.joy,
        love: e.love,
        optimism: e.optimism,
        pessimism: e.pessimism,
        sadness: e.sadness,
        surprise: e.surprise,
        trust: e.trust,
      );

  Map<String, dynamic> toJson() => {
    'anger': anger,
    'anticipation': anticipation,
    'disgust': disgust,
    'fear': fear,
    'joy': joy,
    'love': love,
    'optimism': optimism,
    'pessimism': pessimism,
    'sadness': sadness,
    'surprise': surprise,
    'trust': trust,
  };

  MyAiMsgEmotionEntity toEntity() => MyAiMsgEmotionEntity(
    anger: anger,
    anticipation: anticipation,
    disgust: disgust,
    fear: fear,
    joy: joy,
    love: love,
    optimism: optimism,
    pessimism: pessimism,
    sadness: sadness,
    surprise: surprise,
    trust: trust,
  );
}

/// -------- Sentiment --------
class MyAiMsgSentimentModel {
  final double negative, neutral, positive;

  MyAiMsgSentimentModel({
    required this.negative,
    required this.neutral,
    required this.positive,
  });

  static Either<MyError, MyAiMsgSentimentModel> fromJson(
    Map<String, dynamic> json,
  ) {
    double? negative = double.tryParse(json['negative'].toString());
    if (negative == null) return Left(_error('negative'));

    double? neutral = double.tryParse(json['neutral'].toString());
    if (neutral == null) return Left(_error('neutral'));

    double? positive = double.tryParse(json['positive'].toString());
    if (positive == null) return Left(_error('positive'));

    return Right(
      MyAiMsgSentimentModel(
        negative: negative,
        neutral: neutral,
        positive: positive,
      ),
    );
  }

  static MyAiMsgSentimentModel fromEntity(MyAiMsgSentimentEntity e) =>
      MyAiMsgSentimentModel(
        negative: e.negative,
        neutral: e.neutral,
        positive: e.positive,
      );

  Map<String, dynamic> toJson() => {
    'negative': negative,
    'neutral': neutral,
    'positive': positive,
  };

  MyAiMsgSentimentEntity toEntity() => MyAiMsgSentimentEntity(
    negative: negative,
    neutral: neutral,
    positive: positive,
  );
}

/// -------- Tone --------
class MyAiMsgToneModel {
  final double anger, disgust, fear, joy, neutral, sadness, surprise;

  MyAiMsgToneModel({
    required this.anger,
    required this.disgust,
    required this.fear,
    required this.joy,
    required this.neutral,
    required this.sadness,
    required this.surprise,
  });

  static Either<MyError, MyAiMsgToneModel> fromJson(Map<String, dynamic> json) {
    double? anger = double.tryParse(json['anger'].toString());
    if (anger == null) return Left(_error('anger'));

    double? disgust = double.tryParse(json['disgust'].toString());
    if (disgust == null) return Left(_error('disgust'));

    double? fear = double.tryParse(json['fear'].toString());
    if (fear == null) return Left(_error('fear'));

    double? joy = double.tryParse(json['joy'].toString());
    if (joy == null) return Left(_error('joy'));

    double? neutral = double.tryParse(json['neutral'].toString());
    if (neutral == null) return Left(_error('neutral'));

    double? sadness = double.tryParse(json['sadness'].toString());
    if (sadness == null) return Left(_error('sadness'));

    double? surprise = double.tryParse(json['surprise'].toString());
    if (surprise == null) return Left(_error('surprise'));

    return Right(
      MyAiMsgToneModel(
        anger: anger,
        disgust: disgust,
        fear: fear,
        joy: joy,
        neutral: neutral,
        sadness: sadness,
        surprise: surprise,
      ),
    );
  }

  static MyAiMsgToneModel fromEntity(MyAiMsgToneEntity e) => MyAiMsgToneModel(
    anger: e.anger,
    disgust: e.disgust,
    fear: e.fear,
    joy: e.joy,
    neutral: e.neutral,
    sadness: e.sadness,
    surprise: e.surprise,
  );

  Map<String, dynamic> toJson() => {
    'anger': anger,
    'disgust': disgust,
    'fear': fear,
    'joy': joy,
    'neutral': neutral,
    'sadness': sadness,
    'surprise': surprise,
  };

  MyAiMsgToneEntity toEntity() => MyAiMsgToneEntity(
    anger: anger,
    disgust: disgust,
    fear: fear,
    joy: joy,
    neutral: neutral,
    sadness: sadness,
    surprise: surprise,
  );
}

/// -------- Toxicity --------
class MyAiMsgToxicityModel {
  final double toxic, severeToxic, obscene, threat, insult, identityHate;

  MyAiMsgToxicityModel({
    required this.toxic,
    required this.severeToxic,
    required this.obscene,
    required this.threat,
    required this.insult,
    required this.identityHate,
  });

  static Either<MyError, MyAiMsgToxicityModel> fromJson(
    Map<String, dynamic> json,
  ) {
    double? toxic = double.tryParse(json['toxic'].toString());
    if (toxic == null) return Left(_error('toxic'));

    double? severeToxic = double.tryParse(json['severe_toxic'].toString());
    if (severeToxic == null) return Left(_error('severe_toxic'));

    double? obscene = double.tryParse(json['obscene'].toString());
    if (obscene == null) return Left(_error('obscene'));

    double? threat = double.tryParse(json['threat'].toString());
    if (threat == null) return Left(_error('threat'));

    double? insult = double.tryParse(json['insult'].toString());
    if (insult == null) return Left(_error('insult'));

    double? identityHate = double.tryParse(json['identity_hate'].toString());
    if (identityHate == null) return Left(_error('identity_hate'));

    return Right(
      MyAiMsgToxicityModel(
        toxic: toxic,
        severeToxic: severeToxic,
        obscene: obscene,
        threat: threat,
        insult: insult,
        identityHate: identityHate,
      ),
    );
  }

  static MyAiMsgToxicityModel fromEntity(MyAiMsgToxicityEntity e) =>
      MyAiMsgToxicityModel(
        toxic: e.toxic,
        severeToxic: e.severeToxic,
        obscene: e.obscene,
        threat: e.threat,
        insult: e.insult,
        identityHate: e.identityHate,
      );

  Map<String, dynamic> toJson() => {
    'toxic': toxic,
    'severe_toxic': severeToxic,
    'obscene': obscene,
    'threat': threat,
    'insult': insult,
    'identity_hate': identityHate,
  };

  MyAiMsgToxicityEntity toEntity() => MyAiMsgToxicityEntity(
    toxic: toxic,
    severeToxic: severeToxic,
    obscene: obscene,
    threat: threat,
    insult: insult,
    identityHate: identityHate,
  );
}

/// -------- Raw Analysis --------
class MyAiMsgRawAnalysisModel {
  final MyAiMsgEmotionModel emotion;
  final MyAiMsgSentimentModel sentiment;
  final MyAiMsgToneModel tone;
  final MyAiMsgToxicityModel toxicity;

  MyAiMsgRawAnalysisModel({
    required this.emotion,
    required this.sentiment,
    required this.tone,
    required this.toxicity,
  });

  static Either<MyError, MyAiMsgRawAnalysisModel> fromJson(
    Map<String, dynamic> json,
  ) {
    MyError? error;
    late MyAiMsgEmotionModel emotion;
    late MyAiMsgSentimentModel sentiment;
    late MyAiMsgToneModel tone;
    late MyAiMsgToxicityModel toxicity;

    if (json['emotion'] == null) {
      return Left(MyError('emotion: Missing required field'));
    }
    MyAiMsgEmotionModel.fromJson(
      json['emotion'],
    ).fold((e) => error = e, (v) => emotion = v);
    if (error != null) return Left(error!);

    if (json['sentiment'] == null) {
      return Left(MyError('sentiment: Missing required field'));
    }
    MyAiMsgSentimentModel.fromJson(
      json['sentiment'],
    ).fold((e) => error = e, (v) => sentiment = v);
    if (error != null) return Left(error!);

    if (json['tone'] == null) {
      return Left(MyError('tone: Missing required field'));
    }
    MyAiMsgToneModel.fromJson(
      json['tone'],
    ).fold((e) => error = e, (v) => tone = v);
    if (error != null) return Left(error!);

    if (json['toxicity'] == null) {
      return Left(MyError('toxicity: Missing required field'));
    }
    MyAiMsgToxicityModel.fromJson(
      json['toxicity'],
    ).fold((e) => error = e, (v) => toxicity = v);
    if (error != null) return Left(error!);

    return Right(
      MyAiMsgRawAnalysisModel(
        emotion: emotion,
        sentiment: sentiment,
        tone: tone,
        toxicity: toxicity,
      ),
    );
  }

  static MyAiMsgRawAnalysisModel fromEntity(MyAiMsgRawAnalysisEntity e) =>
      MyAiMsgRawAnalysisModel(
        emotion: MyAiMsgEmotionModel.fromEntity(e.emotion),
        sentiment: MyAiMsgSentimentModel.fromEntity(e.sentiment),
        tone: MyAiMsgToneModel.fromEntity(e.tone),
        toxicity: MyAiMsgToxicityModel.fromEntity(e.toxicity),
      );

  Map<String, dynamic> toJson() => {
    'emotion': emotion.toJson(),
    'sentiment': sentiment.toJson(),
    'tone': tone.toJson(),
    'toxicity': toxicity.toJson(),
  };

  MyAiMsgRawAnalysisEntity toEntity() => MyAiMsgRawAnalysisEntity(
    emotion: emotion.toEntity(),
    sentiment: sentiment.toEntity(),
    tone: tone.toEntity(),
    toxicity: toxicity.toEntity(),
  );
}

/// -------- Overall Analysis --------
class MyAiMsgOverallAnalysisModel {
  final double sentimentOverall,
      toneOverall,
      emotionOverall,
      toxicityOverall,
      finalOverall;

  MyAiMsgOverallAnalysisModel({
    required this.sentimentOverall,
    required this.toneOverall,
    required this.emotionOverall,
    required this.toxicityOverall,
    required this.finalOverall,
  });

  static Either<MyError, MyAiMsgOverallAnalysisModel> fromJson(
    Map<String, dynamic> json,
  ) {
    double? sentimentOverall = double.tryParse(
      json['sentiment_overall'].toString(),
    );
    if (sentimentOverall == null) return Left(_error('sentiment_overall'));

    double? toneOverall = double.tryParse(json['tone_overall'].toString());
    if (toneOverall == null) return Left(_error('tone_overall'));

    double? emotionOverall = double.tryParse(
      json['emotion_overall'].toString(),
    );
    if (emotionOverall == null) return Left(_error('emotion_overall'));

    double? toxicityOverall = double.tryParse(
      json['toxicity_overall'].toString(),
    );
    if (toxicityOverall == null) return Left(_error('toxicity_overall'));

    double? finalOverall = double.tryParse(json['final_overall'].toString());
    if (finalOverall == null) return Left(_error('final_overall'));

    return Right(
      MyAiMsgOverallAnalysisModel(
        sentimentOverall: sentimentOverall,
        toneOverall: toneOverall,
        emotionOverall: emotionOverall,
        toxicityOverall: toxicityOverall,
        finalOverall: finalOverall,
      ),
    );
  }

  static MyAiMsgOverallAnalysisModel fromEntity(MyAiMsgOverallEntity e) =>
      MyAiMsgOverallAnalysisModel(
        sentimentOverall: e.sentimentOverall,
        toneOverall: e.toneOverall,
        emotionOverall: e.emotionOverall,
        toxicityOverall: e.toxicityOverall,
        finalOverall: e.finalOverall,
      );

  Map<String, dynamic> toJson() => {
    'sentiment_overall': sentimentOverall,
    'tone_overall': toneOverall,
    'emotion_overall': emotionOverall,
    'toxicity_overall': toxicityOverall,
    'final_overall': finalOverall,
  };

  MyAiMsgOverallEntity toEntity() => MyAiMsgOverallEntity(
    sentimentOverall: sentimentOverall,
    toneOverall: toneOverall,
    emotionOverall: emotionOverall,
    toxicityOverall: toxicityOverall,
    finalOverall: finalOverall,
  );
}

/// -------- Response (part of MyAiMessageModel) --------
class MyAiMsgResponseModel {
  final MyAiMsgRawAnalysisModel rawAnalysis;
  final MyAiMsgOverallAnalysisModel overallAnalysis;
  final double customFlagsAnalysis;
  final String? transcription;

  MyAiMsgResponseModel({
    required this.rawAnalysis,
    required this.overallAnalysis,
    required this.customFlagsAnalysis,
    this.transcription,
  });

  /// Keep Either<> (parent will fold it).
  static Either<MyError, MyAiMsgResponseModel> fromJson(
    Map<String, dynamic> json,
  ) {
    MyError? error;
    late MyAiMsgRawAnalysisModel rawAnalysis;
    late MyAiMsgOverallAnalysisModel overallAnalysis;

    final mJson = _toStringKeyedMap(json);

    if (mJson['raw_analysis'] == null) {
      return Left(MyError('raw_analysis: Missing required field'));
    }
    MyAiMsgRawAnalysisModel.fromJson(
      mJson['raw_analysis'],
    ).fold((e) => error = e, (v) => rawAnalysis = v);
    if (error != null) return Left(error!);

    if (mJson['overall_analysis'] == null) {
      return Left(MyError('overall_analysis: Missing required field'));
    }
    MyAiMsgOverallAnalysisModel.fromJson(
      mJson['overall_analysis'],
    ).fold((e) => error = e, (v) => overallAnalysis = v);
    if (error != null) return Left(error!);

    // Optional field; default to 0 if missing/unparseable.
    double customFlagsAnalysis = 0;
    final cfaRaw = mJson['custom_flags_analysis'];
    if (cfaRaw != null) {
      final parsed = double.tryParse(cfaRaw.toString());
      if (parsed != null) customFlagsAnalysis = parsed;
    }

    String? transcription;
    final tRaw = mJson['transcription'];
    if (tRaw is String) {
      transcription = tRaw;
    }

    return Right(
      MyAiMsgResponseModel(
        rawAnalysis: rawAnalysis,
        overallAnalysis: overallAnalysis,
        customFlagsAnalysis: customFlagsAnalysis,
        transcription: transcription,
      ),
    );
  }

  static MyAiMsgResponseModel fromEntity(MyAiMsgResponseEntity e) =>
      MyAiMsgResponseModel(
        rawAnalysis: MyAiMsgRawAnalysisModel.fromEntity(e.rawAnalysis),
        overallAnalysis: MyAiMsgOverallAnalysisModel.fromEntity(
          e.overallAnalysis,
        ),
        customFlagsAnalysis: e.customFlagsAnalysis,
        transcription: e.transcription,
      );

  Map<String, dynamic> toJson() => {
    'raw_analysis': rawAnalysis.toJson(),
    'overall_analysis': overallAnalysis.toJson(),
    'custom_flags_analysis': customFlagsAnalysis,
    'transcription': transcription,
  };

  MyAiMsgResponseEntity toEntity() => MyAiMsgResponseEntity(
    rawAnalysis: rawAnalysis.toEntity(),
    overallAnalysis: overallAnalysis.toEntity(),
    customFlagsAnalysis: customFlagsAnalysis,
    transcription: transcription,
  );

  static Map<String, dynamic> _toStringKeyedMap(dynamic input) {
    if (input is! Map) {
      throw ArgumentError('Expected a Map, got ${input.runtimeType}');
    }

    dynamic normalize(dynamic v) {
      if (v is Map) {
        final out = <String, dynamic>{};
        v.forEach((k, value) {
          if (k == null) return; // skip null keys
          out[k is String ? k : k.toString()] = normalize(value);
        });
        return out;
      } else if (v is List) {
        return v.map(normalize).toList();
      }
      return v; // num, String, bool, null, etc.
    }

    return Map<String, dynamic>.from(normalize(input) as Map);
  }

  static MyAiMsgResponseModel empty() => MyAiMsgResponseModel(
    rawAnalysis: MyAiMsgRawAnalysisModel(
      emotion: MyAiMsgEmotionModel(
        anger: 0.0,
        anticipation: 0.0,
        disgust: 0.0,
        fear: 0.0,
        joy: 0.0,
        love: 0.0,
        optimism: 0.0,
        pessimism: 0.0,
        sadness: 0.0,
        surprise: 0.0,
        trust: 0.0,
      ),
      sentiment: MyAiMsgSentimentModel(
        negative: 0.0,
        neutral: 0.0,
        positive: 0.0,
      ),
      tone: MyAiMsgToneModel(
        anger: 0.0,
        disgust: 0.0,
        fear: 0.0,
        joy: 0.0,
        neutral: 0.0,
        sadness: 0.0,
        surprise: 0.0,
      ),
      toxicity: MyAiMsgToxicityModel(
        toxic: 0.0,
        severeToxic: 0.0,
        obscene: 0.0,
        threat: 0.0,
        insult: 0.0,
        identityHate: 0.0,
      ),
    ),
    overallAnalysis: MyAiMsgOverallAnalysisModel(
      sentimentOverall: 0.0,
      toneOverall: 0.0,
      emotionOverall: 0.0,
      toxicityOverall: 0.0,
      finalOverall: 0.0,
    ),
    customFlagsAnalysis: 0.0,
    transcription: null,
  );
}
