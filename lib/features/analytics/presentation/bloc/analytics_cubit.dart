// analytics_cubit.dart
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../journals/domain/entities/jnl_entity.dart';
import '../../../journals/domain/usecases/jnl_local_usecases.dart';

// States
abstract class AnalyticsState {}

class AnalyticsInitial extends AnalyticsState {}

class AnalyticsLoading extends AnalyticsState {}

class AnalyticsLoaded extends AnalyticsState {
  final List<MyAiMessageEntity> messages;
  final AnalyticsFilter filter;
  final AnalyticsData data;

  AnalyticsLoaded({
    required this.messages,
    required this.filter,
    required this.data,
  });
}

class AnalyticsError extends AnalyticsState {
  final String message;

  AnalyticsError(this.message);
}

// Filter enum
enum AnalyticsFilter { overall, lastWeek, lastMonth }

// Aggregated analytics data
class AnalyticsData {
  final double overallScore; // -1 to 1
  final double customFlagsScore; // -1 to 1
  final List<SessionData> sessions;

  // Individual aspect overall scores (all -1 to 1)
  final double sentimentOverall;
  final double toneOverall;
  final double emotionOverall;
  final double toxicityOverall;

  // Detailed breakdown (all 0 to 1)
  final SentimentData sentiment;
  final ToneData tone;
  final EmotionData emotion;
  final ToxicityData toxicity;

  // Trend data (differences in -2 to 2 range)
  final double sentimentTrend;
  final double toneTrend;
  final double emotionTrend;
  final double toxicityTrend;

  AnalyticsData({
    required this.overallScore,
    required this.customFlagsScore,
    required this.sessions,
    required this.sentimentOverall,
    required this.toneOverall,
    required this.emotionOverall,
    required this.toxicityOverall,
    required this.sentiment,
    required this.tone,
    required this.emotion,
    required this.toxicity,
    required this.sentimentTrend,
    required this.toneTrend,
    required this.emotionTrend,
    required this.toxicityTrend,
  });
}

class SessionData {
  final DateTime timestamp;
  final double score; // -1 to 1

  SessionData(this.timestamp, this.score);
}

class SentimentData {
  final double negative; // 0 to 1
  final double neutral; // 0 to 1
  final double positive; // 0 to 1

  SentimentData(this.negative, this.neutral, this.positive);
}

class ToneData {
  final double anger; // 0 to 1
  final double disgust; // 0 to 1
  final double fear; // 0 to 1
  final double joy; // 0 to 1
  final double neutral; // 0 to 1
  final double sadness; // 0 to 1
  final double surprise; // 0 to 1

  ToneData({
    required this.anger,
    required this.disgust,
    required this.fear,
    required this.joy,
    required this.neutral,
    required this.sadness,
    required this.surprise,
  });
}

class EmotionData {
  final double anger; // 0 to 1
  final double anticipation; // 0 to 1
  final double disgust; // 0 to 1
  final double fear; // 0 to 1
  final double joy; // 0 to 1
  final double love; // 0 to 1
  final double optimism; // 0 to 1
  final double pessimism; // 0 to 1
  final double sadness; // 0 to 1
  final double surprise; // 0 to 1
  final double trust; // 0 to 1

  EmotionData({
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

class ToxicityData {
  final double toxic; // 0 to 1
  final double severeToxic; // 0 to 1
  final double obscene; // 0 to 1
  final double threat; // 0 to 1
  final double insult; // 0 to 1
  final double identityHate; // 0 to 1

  ToxicityData({
    required this.toxic,
    required this.severeToxic,
    required this.obscene,
    required this.threat,
    required this.insult,
    required this.identityHate,
  });
}

// Cubit
class AnalyticsCubit extends Cubit<AnalyticsState> {
  final MyGetAllAiMessageByProfileUC getAllMessagesUC;
  String? currentProfileId;

  AnalyticsCubit(this.getAllMessagesUC) : super(AnalyticsInitial());

  Future<void> loadAnalytics(
    String profileId, {
    AnalyticsFilter filter = AnalyticsFilter.overall,
  }) async {
    emit(AnalyticsLoading());
    currentProfileId = profileId;

    if (currentProfileId?.trim().isEmpty ?? true) {
      emit(AnalyticsError('Select a profile to view analysis.'));
      return;
    }

    final result = await getAllMessagesUC(param: profileId);

    result.fold((error) => emit(AnalyticsError(error.message)), (messages) {
      if (messages.isEmpty) {
        emit(AnalyticsError('No data available for analysis'));
        return;
      }

      // Filter messages based on selected filter
      final filteredMessages = _filterMessages(messages, filter);

      if (filteredMessages.isEmpty) {
        emit(AnalyticsError('No data available for selected time period'));
        return;
      }

      // Calculate analytics
      final analyticsData = _calculateAnalytics(filteredMessages);

      emit(
        AnalyticsLoaded(
          messages: filteredMessages,
          filter: filter,
          data: analyticsData,
        ),
      );
    });
  }

  void changeFilter(AnalyticsFilter filter) {
    if (currentProfileId != null) {
      loadAnalytics(currentProfileId!, filter: filter);
    }
  }

  List<MyAiMessageEntity> _filterMessages(
    List<MyAiMessageEntity> messages,
    AnalyticsFilter filter,
  ) {
    final now = DateTime.now();

    switch (filter) {
      case AnalyticsFilter.lastWeek:
        final weekAgo = now.subtract(const Duration(days: 7));
        return messages
            .where((m) => m.lastModifiedAt.isAfter(weekAgo))
            .toList();

      case AnalyticsFilter.lastMonth:
        final monthAgo = now.subtract(const Duration(days: 30));
        return messages
            .where((m) => m.lastModifiedAt.isAfter(monthAgo))
            .toList();

      case AnalyticsFilter.overall:
        return messages;
    }
  }

  AnalyticsData _calculateAnalytics(List<MyAiMessageEntity> messages) {
    // Sort messages by date for trend calculation
    final sortedMessages = List<MyAiMessageEntity>.from(messages)
      ..sort((a, b) => a.lastModifiedAt.compareTo(b.lastModifiedAt));

    // Calculate averages
    double avgOverall = 0;
    double avgCustomFlags = 0;
    double avgSentimentOverall = 0;
    double avgToneOverall = 0;
    double avgEmotionOverall = 0;
    double avgToxicityOverall = 0;

    // Detailed metrics (0 to 1 range)
    double avgSentimentNeg = 0, avgSentimentNeu = 0, avgSentimentPos = 0;
    double avgToneAnger = 0,
        avgToneDisgust = 0,
        avgToneFear = 0,
        avgToneJoy = 0;
    double avgToneNeutral = 0, avgToneSadness = 0, avgToneSurprise = 0;
    double avgEmotionAnger = 0,
        avgEmotionAnticipation = 0,
        avgEmotionDisgust = 0;
    double avgEmotionFear = 0, avgEmotionJoy = 0, avgEmotionLove = 0;
    double avgEmotionOptimism = 0,
        avgEmotionPessimism = 0,
        avgEmotionSadness = 0;
    double avgEmotionSurprise = 0, avgEmotionTrust = 0;
    double avgToxicToxic = 0, avgToxicSevere = 0, avgToxicObscene = 0;
    double avgToxicThreat = 0, avgToxicInsult = 0, avgToxicIdentity = 0;

    for (var msg in messages) {
      // Overall scores from API (already -1 to 1)
      avgOverall += msg.response.overallAnalysis.finalOverall;
      avgCustomFlags += msg.response.customFlagsAnalysis;
      avgSentimentOverall += msg.response.overallAnalysis.sentimentOverall;
      avgToneOverall += msg.response.overallAnalysis.toneOverall;
      avgEmotionOverall += msg.response.overallAnalysis.emotionOverall;
      avgToxicityOverall += msg.response.overallAnalysis.toxicityOverall;

      // Raw detailed metrics (0 to 1)
      avgSentimentNeg += msg.response.rawAnalysis.sentiment.negative;
      avgSentimentNeu += msg.response.rawAnalysis.sentiment.neutral;
      avgSentimentPos += msg.response.rawAnalysis.sentiment.positive;

      avgToneAnger += msg.response.rawAnalysis.tone.anger;
      avgToneDisgust += msg.response.rawAnalysis.tone.disgust;
      avgToneFear += msg.response.rawAnalysis.tone.fear;
      avgToneJoy += msg.response.rawAnalysis.tone.joy;
      avgToneNeutral += msg.response.rawAnalysis.tone.neutral;
      avgToneSadness += msg.response.rawAnalysis.tone.sadness;
      avgToneSurprise += msg.response.rawAnalysis.tone.surprise;

      avgEmotionAnger += msg.response.rawAnalysis.emotion.anger;
      avgEmotionAnticipation += msg.response.rawAnalysis.emotion.anticipation;
      avgEmotionDisgust += msg.response.rawAnalysis.emotion.disgust;
      avgEmotionFear += msg.response.rawAnalysis.emotion.fear;
      avgEmotionJoy += msg.response.rawAnalysis.emotion.joy;
      avgEmotionLove += msg.response.rawAnalysis.emotion.love;
      avgEmotionOptimism += msg.response.rawAnalysis.emotion.optimism;
      avgEmotionPessimism += msg.response.rawAnalysis.emotion.pessimism;
      avgEmotionSadness += msg.response.rawAnalysis.emotion.sadness;
      avgEmotionSurprise += msg.response.rawAnalysis.emotion.surprise;
      avgEmotionTrust += msg.response.rawAnalysis.emotion.trust;

      avgToxicToxic += msg.response.rawAnalysis.toxicity.toxic;
      avgToxicSevere += msg.response.rawAnalysis.toxicity.severeToxic;
      avgToxicObscene += msg.response.rawAnalysis.toxicity.obscene;
      avgToxicThreat += msg.response.rawAnalysis.toxicity.threat;
      avgToxicInsult += msg.response.rawAnalysis.toxicity.insult;
      avgToxicIdentity += msg.response.rawAnalysis.toxicity.identityHate;
    }

    final count = messages.length;

    // Normalize overall scores
    avgOverall /= count;
    avgCustomFlags /= count;
    avgSentimentOverall /= count;
    avgToneOverall /= count;
    avgEmotionOverall /= count;
    avgToxicityOverall /= count;

    // Session data for timeline chart
    final sessions = sortedMessages
        .map(
          (m) => SessionData(
            m.lastModifiedAt,
            m.response.overallAnalysis.finalOverall,
          ),
        )
        .toList();

    // Calculate trends (comparing first half vs second half)
    final trends = _calculateTrends(sortedMessages);

    return AnalyticsData(
      overallScore: avgOverall,
      customFlagsScore: avgCustomFlags,
      sentimentOverall: avgSentimentOverall,
      toneOverall: avgToneOverall,
      emotionOverall: avgEmotionOverall,
      toxicityOverall: avgToxicityOverall,
      sessions: sessions,
      sentiment: SentimentData(
        avgSentimentNeg / count,
        avgSentimentNeu / count,
        avgSentimentPos / count,
      ),
      tone: ToneData(
        anger: avgToneAnger / count,
        disgust: avgToneDisgust / count,
        fear: avgToneFear / count,
        joy: avgToneJoy / count,
        neutral: avgToneNeutral / count,
        sadness: avgToneSadness / count,
        surprise: avgToneSurprise / count,
      ),
      emotion: EmotionData(
        anger: avgEmotionAnger / count,
        anticipation: avgEmotionAnticipation / count,
        disgust: avgEmotionDisgust / count,
        fear: avgEmotionFear / count,
        joy: avgEmotionJoy / count,
        love: avgEmotionLove / count,
        optimism: avgEmotionOptimism / count,
        pessimism: avgEmotionPessimism / count,
        sadness: avgEmotionSadness / count,
        surprise: avgEmotionSurprise / count,
        trust: avgEmotionTrust / count,
      ),
      toxicity: ToxicityData(
        toxic: avgToxicToxic / count,
        severeToxic: avgToxicSevere / count,
        obscene: avgToxicObscene / count,
        threat: avgToxicThreat / count,
        insult: avgToxicInsult / count,
        identityHate: avgToxicIdentity / count,
      ),
      sentimentTrend: trends['sentiment']!,
      toneTrend: trends['tone']!,
      emotionTrend: trends['emotion']!,
      toxicityTrend: trends['toxicity']!,
    );
  }

  Map<String, double> _calculateTrends(List<MyAiMessageEntity> sortedMessages) {
    if (sortedMessages.length < 4) {
      // Need at least 4 messages for meaningful comparison (2 in each half)
      return {'sentiment': 0, 'tone': 0, 'emotion': 0, 'toxicity': 0};
    }

    // Use first 40% vs last 40% to avoid edge cases with middle values
    final firstCount = (sortedMessages.length * 0.4).ceil();
    final lastCount = (sortedMessages.length * 0.4).ceil();

    final firstHalf = sortedMessages.sublist(0, firstCount);
    final secondHalf = sortedMessages.sublist(
      sortedMessages.length - lastCount,
    );

    double calcAvg(
      List<MyAiMessageEntity> msgs,
      double Function(MyAiMessageEntity) getValue,
    ) {
      if (msgs.isEmpty) return 0;
      return msgs.map(getValue).reduce((a, b) => a + b) / msgs.length;
    }

    final sentimentFirst = calcAvg(
      firstHalf,
      (m) => m.response.overallAnalysis.sentimentOverall,
    );
    final sentimentSecond = calcAvg(
      secondHalf,
      (m) => m.response.overallAnalysis.sentimentOverall,
    );

    final toneFirst = calcAvg(
      firstHalf,
      (m) => m.response.overallAnalysis.toneOverall,
    );
    final toneSecond = calcAvg(
      secondHalf,
      (m) => m.response.overallAnalysis.toneOverall,
    );

    final emotionFirst = calcAvg(
      firstHalf,
      (m) => m.response.overallAnalysis.emotionOverall,
    );
    final emotionSecond = calcAvg(
      secondHalf,
      (m) => m.response.overallAnalysis.emotionOverall,
    );

    final toxicityFirst = calcAvg(
      firstHalf,
      (m) => m.response.overallAnalysis.toxicityOverall,
    );
    final toxicitySecond = calcAvg(
      secondHalf,
      (m) => m.response.overallAnalysis.toxicityOverall,
    );

    return {
      'sentiment': sentimentSecond - sentimentFirst,
      'tone': toneSecond - toneFirst,
      'emotion': emotionSecond - emotionFirst,
      'toxicity': toxicitySecond - toxicityFirst,
    };
  }
}
