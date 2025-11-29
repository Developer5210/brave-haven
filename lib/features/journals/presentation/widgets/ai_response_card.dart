import 'package:app/app/themes/app_styles.dart';
import 'package:app/app/themes/colors.dart';
import 'package:app/core/constants/assets.dart';
import 'package:app/shared/widgets/spaces.dart';
import 'package:flutter/material.dart';

import '../../domain/entities/jnl_entity.dart';
import 'analysis_helpers.dart';
import 'transcription_tile.dart';

class AiResponseCard extends StatelessWidget {
  final MyAiMessageEntity message;

  const AiResponseCard({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    final transcription = message.response.transcription?.trim() ?? '';
    final hasTranscription = transcription.isNotEmpty;

    return Column(
      children: [
        _buildHeader(),
        const SpaceH10(),
        _buildCard(hasTranscription, transcription),
      ],
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 25,
          backgroundColor: MyAppColors.lightPrimary3,
          child: Image.asset(MyAssets.ai),
        ),
        const SpaceW4(),
        Text('AI Analysis Response', style: AppStyles.body()),
      ],
    );
  }

  Widget _buildCard(bool hasTranscription, String transcription) {
    return Padding(
      padding: const EdgeInsets.only(left: 20.0),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.zero,
            topRight: Radius.circular(15),
            bottomLeft: Radius.circular(15),
            bottomRight: Radius.circular(15),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: Column(
          children: [
            if (hasTranscription) ...[
              TranscriptionTile(transcription: transcription),
              const Divider(height: 1, thickness: 1),
            ],
            Theme(
              data: ThemeData(dividerColor: Colors.transparent),
              child: ExpansionTile(
                tilePadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 2,
                ),
                childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                title: _CollapsedHeader(message: message),
                children: _ExpandedContent(message: message).build(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CollapsedHeader extends StatelessWidget {
  final MyAiMessageEntity message;

  const _CollapsedHeader({required this.message});

  @override
  Widget build(BuildContext context) {
    final customScore = message.response.customFlagsAnalysis;
    final overallScore = message.response.overallAnalysis.finalOverall;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _MiniSection(title: 'Custom Flags', value: customScore),
        const SizedBox(height: 12),
        _MiniSection(title: 'AI Insights', value: overallScore),
        const SizedBox(height: 8),
      ],
    );
  }
}

class _MiniSection extends StatelessWidget {
  final String title;
  final double value;

  const _MiniSection({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    final color = AnalysisHelpers.getSignedColor(value);
    final word = AnalysisHelpers.getFlagWord(value);
    final displayPct = AnalysisHelpers.getDisplayPercentage(value);
    final pct = (displayPct * 100).toStringAsFixed(0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppStyles.body2()),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(child: Text(word, style: AppStyles.body3())),
            Text('$pct%', style: AppStyles.body4()),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: LinearProgressIndicator(
            value: displayPct,
            minHeight: 6,
            backgroundColor: const Color(0xFFE5E7EB),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}

class _ExpandedContent {
  final MyAiMessageEntity message;

  const _ExpandedContent({required this.message});

  List<Widget> build() {
    final overall = message.response.overallAnalysis;
    final raw = message.response.rawAnalysis;

    return [
      const SizedBox(height: 8),
      _AnalysisSection(
        title: 'Overall Analysis',
        children: [
          _KeyValueItem(
            label: 'Sentiment Overall',
            value: overall.sentimentOverall,
          ),
          _KeyValueItem(label: 'Tone Overall', value: overall.toneOverall),
          _KeyValueItem(
            label: 'Emotion Overall',
            value: overall.emotionOverall,
          ),
          _KeyValueItem(
            label: 'Toxicity Overall',
            value: overall.toxicityOverall,
          ),
        ],
      ),
      const SizedBox(height: 14),
      _AnalysisSection(
        title: 'Sentiment Analysis',
        children: [
          _ProgressBarItem(label: 'Positive', value: raw.sentiment.positive),
          _ProgressBarItem(label: 'Neutral', value: raw.sentiment.neutral),
          _ProgressBarItem(label: 'Negative', value: raw.sentiment.negative),
        ],
      ),
      const SizedBox(height: 14),
      _AnalysisSection(
        title: 'Tone Analysis',
        children: [
          _ProgressBarItem(label: 'Joy', value: raw.tone.joy),
          _ProgressBarItem(label: 'Anger', value: raw.tone.anger),
          _ProgressBarItem(label: 'Sadness', value: raw.tone.sadness),
          _ProgressBarItem(label: 'Fear', value: raw.tone.fear),
          _ProgressBarItem(label: 'Disgust', value: raw.tone.disgust),
          _ProgressBarItem(label: 'Surprise', value: raw.tone.surprise),
          _ProgressBarItem(label: 'Neutral', value: raw.tone.neutral),
        ],
      ),
      const SizedBox(height: 14),
      _AnalysisSection(
        title: 'Emotion Analysis',
        children: [
          _ProgressBarItem(label: 'Joy', value: raw.emotion.joy),
          _ProgressBarItem(label: 'Trust', value: raw.emotion.trust),
          _ProgressBarItem(label: 'Fear', value: raw.emotion.fear),
          _ProgressBarItem(label: 'Surprise', value: raw.emotion.surprise),
          _ProgressBarItem(label: 'Sadness', value: raw.emotion.sadness),
          _ProgressBarItem(label: 'Disgust', value: raw.emotion.disgust),
          _ProgressBarItem(label: 'Anger', value: raw.emotion.anger),
          _ProgressBarItem(
            label: 'Anticipation',
            value: raw.emotion.anticipation,
          ),
          _ProgressBarItem(label: 'Optimism', value: raw.emotion.optimism),
          _ProgressBarItem(label: 'Love', value: raw.emotion.love),
          _ProgressBarItem(label: 'Pessimism', value: raw.emotion.pessimism),
        ],
      ),
      const SizedBox(height: 14),
      _AnalysisSection(
        title: 'Custom Flags',
        children: [
          _KeyValueItem(
            label: 'Custom Flags Score',
            value: message.response.customFlagsAnalysis,
          ),
        ],
      ),
    ];
  }
}

class _AnalysisSection extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _AnalysisSection({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 13,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFFCFCFD),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE5E7EB)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: children,
          ),
        ),
      ],
    );
  }
}

class _ProgressBarItem extends StatelessWidget {
  final String label;
  final double value;

  const _ProgressBarItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final color = AnalysisHelpers.getAttributeColor(label, value);
    final displayValue = AnalysisHelpers.getAbsoluteValue(value);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade700,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: displayValue,
                minHeight: 8,
                backgroundColor: Colors.grey.shade300,
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 45,
            child: Text(
              '${(displayValue * 100).toStringAsFixed(0)}%',
              textAlign: TextAlign.right,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _KeyValueItem extends StatelessWidget {
  final String label;
  final double value;

  const _KeyValueItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final color = AnalysisHelpers.getSignedColor(value);
    final displayPct = AnalysisHelpers.getDisplayPercentage(value);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade700,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: color.withValues(alpha: .14),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: color.withValues(alpha: .28)),
            ),
            child: Text(
              '${(displayPct * 100).toStringAsFixed(1)}%',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
