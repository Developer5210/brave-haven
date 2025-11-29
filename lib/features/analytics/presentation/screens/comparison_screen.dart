// comparison_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/analytics_cubit.dart';
import '../utils/analytics_colors.dart';

class ComparisonScreen extends StatefulWidget {
  final String profileId;

  const ComparisonScreen({Key? key, required this.profileId}) : super(key: key);

  @override
  State<ComparisonScreen> createState() => _ComparisonScreenState();
}

class _ComparisonScreenState extends State<ComparisonScreen> {
  AnalyticsFilter period1 = AnalyticsFilter.lastWeek;
  AnalyticsFilter period2 = AnalyticsFilter.lastMonth;

  AnalyticsData? data1;
  AnalyticsData? data2;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadComparison();
  }

  Future<void> _loadComparison() async {
    setState(() => isLoading = true);

    final cubit = context.read<AnalyticsCubit>();

    // Load first period
    await cubit.loadAnalytics(widget.profileId, filter: period1);
    final state1 = cubit.state;
    if (state1 is AnalyticsLoaded) {
      data1 = state1.data;
    }

    // Load second period
    await cubit.loadAnalytics(widget.profileId, filter: period2);
    final state2 = cubit.state;
    if (state2 is AnalyticsLoaded) {
      data2 = state2.data;
    }

    setState(() => isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AnalyticsColors.scaffoldBackground,
      appBar: AppBar(
        title: const Text('Period Comparison'),
        backgroundColor: AnalyticsColors.primaryPurple,
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: AnalyticsColors.primaryPurple,
              ),
            )
          : SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Period Selectors
                    _buildPeriodSelectors(),

                    const SizedBox(height: 24),

                    if (data1 != null && data2 != null) ...[
                      // Overall Comparison
                      _buildComparisonCard(
                        'Overall Score',
                        data1!.overallScore,
                        data2!.overallScore,
                      ),

                      const SizedBox(height: 16),

                      _buildComparisonCard(
                        'Custom Flags',
                        data1!.customFlagsScore,
                        data2!.customFlagsScore,
                      ),

                      const SizedBox(height: 24),

                      const Text(
                        'Aspect Comparisons',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: AnalyticsColors.textPrimary,
                        ),
                      ),

                      const SizedBox(height: 16),

                      _buildComparisonCard(
                        'Sentiment',
                        data1!.sentimentOverall,
                        data2!.sentimentOverall,
                      ),

                      const SizedBox(height: 16),

                      _buildComparisonCard(
                        'Tone',
                        data1!.toneOverall,
                        data2!.toneOverall,
                      ),

                      const SizedBox(height: 16),

                      _buildComparisonCard(
                        'Emotion',
                        data1!.emotionOverall,
                        data2!.emotionOverall,
                      ),

                      const SizedBox(height: 16),

                      _buildComparisonCard(
                        'Toxicity',
                        data1!.toxicityOverall,
                        data2!.toxicityOverall,
                      ),

                      const SizedBox(height: 24),

                      _buildInsightsCard(),
                    ],
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildPeriodSelectors() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Compare Periods',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AnalyticsColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildPeriodDropdown('Period 1', period1, (value) {
                    setState(() => period1 = value!);
                    _loadComparison();
                  }),
                ),
                const SizedBox(width: 16),
                const Icon(
                  Icons.compare_arrows,
                  color: AnalyticsColors.primaryPurple,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildPeriodDropdown('Period 2', period2, (value) {
                    setState(() => period2 = value!);
                    _loadComparison();
                  }),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPeriodDropdown(
    String label,
    AnalyticsFilter value,
    void Function(AnalyticsFilter?) onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: AnalyticsColors.textSecondary,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            border: Border.all(color: AnalyticsColors.primaryPurple),
            borderRadius: BorderRadius.circular(8),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<AnalyticsFilter>(
              value: value,
              isExpanded: true,
              icon: const Icon(
                Icons.arrow_drop_down,
                color: AnalyticsColors.primaryPurple,
              ),
              style: const TextStyle(
                fontSize: 14,
                color: AnalyticsColors.textPrimary,
              ),
              onChanged: onChanged,
              items: const [
                DropdownMenuItem(
                  value: AnalyticsFilter.overall,
                  child: Text('Overall'),
                ),
                DropdownMenuItem(
                  value: AnalyticsFilter.lastWeek,
                  child: Text('Last Week'),
                ),
                DropdownMenuItem(
                  value: AnalyticsFilter.lastMonth,
                  child: Text('Last Month'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildComparisonCard(String title, double value1, double value2) {
    final difference = value2 - value1;
    final percentChange = value1.abs() > 0.001
        ? ((difference / value1.abs()) * 100)
        : 0.0;
    final isImprovement = difference > 0;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AnalyticsColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _buildScoreColumn('Period 1', value1)),
                Container(
                  width: 1,
                  height: 50,
                  color: AnalyticsColors.chartGrid,
                ),
                Expanded(child: _buildScoreColumn('Period 2', value2)),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color:
                    (isImprovement
                            ? AnalyticsColors.scoreGreen
                            : AnalyticsColors.scoreRed)
                        .withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    isImprovement ? Icons.trending_up : Icons.trending_down,
                    color: isImprovement
                        ? AnalyticsColors.scoreGreen
                        : AnalyticsColors.scoreRed,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${isImprovement ? '+' : ''}${AnalyticsColors.formatScore(difference)} '
                    '(${percentChange.toStringAsFixed(1)}%)',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: isImprovement
                          ? AnalyticsColors.scoreGreen
                          : AnalyticsColors.scoreRed,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScoreColumn(String label, double value) {
    final color = AnalyticsColors.getScoreColor(value);

    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: AnalyticsColors.textSecondary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          AnalyticsColors.formatScore(value),
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildInsightsCard() {
    if (data1 == null || data2 == null) return const SizedBox();

    final improvements = <String>[];
    final declines = <String>[];

    _analyzeChange(
      'Overall Score',
      data1!.overallScore,
      data2!.overallScore,
      improvements,
      declines,
    );
    _analyzeChange(
      'Sentiment',
      data1!.sentimentOverall,
      data2!.sentimentOverall,
      improvements,
      declines,
    );
    _analyzeChange(
      'Tone',
      data1!.toneOverall,
      data2!.toneOverall,
      improvements,
      declines,
    );
    _analyzeChange(
      'Emotion',
      data1!.emotionOverall,
      data2!.emotionOverall,
      improvements,
      declines,
    );
    _analyzeChange(
      'Toxicity',
      data1!.toxicityOverall,
      data2!.toxicityOverall,
      improvements,
      declines,
    );

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.lightbulb_outline,
                  color: AnalyticsColors.primaryPurple,
                  size: 24,
                ),
                const SizedBox(width: 8),
                const Text(
                  'Analysis Summary',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (improvements.isNotEmpty) ...[
              const Text(
                'Improvements:',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AnalyticsColors.scoreGreen,
                ),
              ),
              ...improvements.map(
                (i) => Padding(
                  padding: const EdgeInsets.only(left: 16, top: 4),
                  child: Text('• $i', style: const TextStyle(fontSize: 13)),
                ),
              ),
              const SizedBox(height: 8),
            ],
            if (declines.isNotEmpty) ...[
              const Text(
                'Areas needing attention:',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AnalyticsColors.scoreRed,
                ),
              ),
              ...declines.map(
                (d) => Padding(
                  padding: const EdgeInsets.only(left: 16, top: 4),
                  child: Text('• $d', style: const TextStyle(fontSize: 13)),
                ),
              ),
            ],
            if (improvements.isEmpty && declines.isEmpty)
              const Padding(
                padding: EdgeInsets.only(left: 16, top: 4),
                child: Text(
                  'No significant changes detected between periods.',
                  style: TextStyle(
                    fontSize: 13,
                    color: AnalyticsColors.textSecondary,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _analyzeChange(
    String aspect,
    double oldValue,
    double newValue,
    List<String> improvements,
    List<String> declines,
  ) {
    final change = newValue - oldValue;

    // Use significance threshold from AnalyticsColors
    if (change.abs() < AnalyticsColors.significanceThreshold) {
      return; // Not significant enough to report
    }

    if (change > 0) {
      improvements.add(
        '$aspect improved by ${AnalyticsColors.formatScore(change)}',
      );
    } else {
      declines.add(
        '$aspect declined by ${AnalyticsColors.formatScore(change.abs())}',
      );
    }
  }
}
