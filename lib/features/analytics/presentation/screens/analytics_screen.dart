import 'package:app/app/routes/route_names.dart';
import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/themes/app_styles.dart';
import '../../../../app/themes/colors.dart';
import '../../../../core/constants/assets.dart';
import '../../../../core/service_locator.dart';
import '../../../../shared/widgets/app_bar.dart';
import '../../../../shared/widgets/app_drop_down.dart';
import '../../../../shared/widgets/sheet_card.dart';
import '../../../../shared/widgets/spaces.dart';
import '../../../interest_profiles/domain/entities/interest_profile_entity.dart';
import '../../../interest_profiles/domain/usecases/interest_profile_usecases.dart';
import '../../../journals/domain/usecases/jnl_local_usecases.dart';
import '../bloc/analytics_cubit.dart';
import '../utils/analytics_colors.dart';
import '../widgets/gauge_widget.dart';
import '../widgets/session_timeline_chart.dart';
import 'filter_menu.dart';

class AnalyticsScreen extends StatelessWidget {
  final String profileId;
  final bool showDropDown;

  const AnalyticsScreen({
    super.key,
    required this.profileId,
    required this.showDropDown,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => AnalyticsCubit(
        sl<
          MyGetAllAiMessageByProfileUC
        >(), // Use get_it directly instead of context.read()
      )..loadAnalytics(profileId),
      child: BlocBuilder<AnalyticsCubit, AnalyticsState>(
        builder: (context, state) {
          return Scaffold(
            appBar: AppBarWidget(
              title: 'Analysis Report',
              showCustomIcon: state is AnalyticsLoaded,
              customIconPressed: () {
                if (state is AnalyticsLoaded) {
                  showDialog(
                    context: context,
                    builder: (contextp) {
                      return AlertDialog(
                        backgroundColor: Colors.transparent,
                        content: FilterPopupMenu(
                          currentFilter: state.filter,
                          onClose: () {
                            Navigator.pop(context);
                          },
                          cubit: context.read<AnalyticsCubit>(),
                        ),
                      );
                    },
                  );
                }
              },
              customIcon: Icons.calendar_today_outlined,
            ),
            body: SheetCard(
              child: Column(
                children: [
                  // ✅ Always show dropdown if flag true
                  if (showDropDown == true)
                    Padding(
                      padding: const EdgeInsets.only(
                        top: 10.0,
                        left: 15,
                        right: 15,
                      ),
                      child: _buildFilterSection(context),
                    ),

                  const SizedBox(height: 16),

                  // ✅ Then react to cubit states below
                  Expanded(
                    child: Builder(
                      builder: (context) {
                        final state = context.watch<AnalyticsCubit>().state;

                        if (state is AnalyticsLoading) {
                          return const Center(
                            child: CircularProgressIndicator(
                              color: AnalyticsColors.primaryPurple,
                            ),
                          );
                        }

                        if (state is AnalyticsError) {
                          return Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.error_outline,
                                  size: 64,
                                  color: MyAppColors.themeGrey,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  state.message,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    color: AnalyticsColors.textSecondary,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          );
                        }

                        if (state is AnalyticsLoaded) {
                          return RefreshIndicator(
                            onRefresh: () async {
                              context.read<AnalyticsCubit>().loadAnalytics(
                                profileId,
                                filter: state.filter,
                              );
                            },
                            color: AnalyticsColors.primaryPurple,
                            child: SingleChildScrollView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              child: Column(
                                children: [
                                  const SizedBox(height: 16),
                                  _buildGaugesSection(state.data),
                                  const SizedBox(height: 24),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                    ),
                                    child: SessionTimelineChart(
                                      sessions: state.data.sessions,
                                    ),
                                  ),
                                  const SizedBox(height: 24),
                                  _buildAspectCards(context, state.data),
                                  const SizedBox(height: 24),
                                ],
                              ),
                            ),
                          );
                        }

                        return const Center(
                          child: Text(
                            'Please select a profile to view analytics.',
                            style: TextStyle(
                              color: AnalyticsColors.textSecondary,
                              fontSize: 15,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildFilterSection(BuildContext context) {
    return FutureBuilder(
      future: sl<GetAllInterestProfilesUseCase>().call(param: null),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(
              color: AnalyticsColors.primaryPurple,
            ),
          );
        }

        if (snapshot.hasError) {
          return const Text(
            'Failed to load profiles',
            style: TextStyle(color: Colors.red),
          );
        }

        final result = snapshot.data;

        return result?.fold(
              (error) => Text(
                'Error: ${error.message}',
                style: const TextStyle(color: Colors.red),
              ),
              (profiles) {
                if (profiles.isEmpty) {
                  return const Text('No profile(s) found');
                }

                // Dropdown items
                final List<DropdownMenuItem<InterestProfileEntity>> items =
                    profiles
                        .map(
                          (p) => DropdownMenuItem<InterestProfileEntity>(
                            value: p,
                            child: Text(p.name),
                          ),
                        )
                        .toList();

                final cubit = context.watch<AnalyticsCubit>();
                final String? currentId = cubit.currentProfileId ?? profileId;
                InterestProfileEntity? selectedProfile;
                if (currentId != null && currentId.trim().isNotEmpty) {
                  selectedProfile = profiles.firstWhereOrNull(
                    (p) => p.profileId == currentId,
                  );
                }

                return AppDropdownButton<InterestProfileEntity>(
                  label: 'Select Profile',
                  value: selectedProfile,
                  items: items,
                  onChanged: (InterestProfileEntity? newProfile) {
                    if (newProfile != null) {
                      context.read<AnalyticsCubit>().loadAnalytics(
                        newProfile.profileId,
                      );
                    }
                  },
                  prefixIcon: const Icon(Icons.person_outline),
                  isRequired: false,
                  showLabel: false,
                );
              },
            ) ??
            const Text('No data available');
      },
    );
  }

  Widget _buildGaugesSection(AnalyticsData data) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 24),
      color: Colors.white,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Expanded(
            child: GaugeWidget(title: 'AI Flag', value: data.overallScore),
          ),
          Container(width: 1, height: 150, color: AnalyticsColors.chartGrid),
          Expanded(
            child: GaugeWidget(
              title: 'Custom Flag',
              value: data.customFlagsScore,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAspectCards(BuildContext context, AnalyticsData data) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Detailed Analysis', style: AppStyles.body()),
          const SizedBox(height: 16),

          // Sentiment
          _buildAspectRow(
            context: context,
            title: 'Sentiment',
            icon: _sentimentIcon,
            status: 'Positive',
            statusColor: MyAppColors.lightGreen,
            statusTextColor: MyAppColors.green,
            score: _formatScore(_calculateAspectScore(data.sentiment)),
            trend: data.sentimentTrend,
            trendColor: Colors.red.shade600,
            onTap: () => context.push(
              MyRouteNames.sentimentDetail,
              extra: {'data': data.sentiment},
            ),
          ),
          const SizedBox(height: 12),

          // Tone
          _buildAspectRow(
            context: context,
            title: 'Tone',
            icon: _toneIcon,
            status: 'Neutral',
            statusColor: Colors.blue.shade200,
            statusTextColor: Colors.blue.shade700,
            score: _formatScore(_calculateToneScore(data.tone)),
            trend: data.toneTrend,
            trendColor: Colors.green.shade600,
            onTap: () => context.push(
              MyRouteNames.toneDetail,
              extra: {'data': data.tone},
            ),
          ),
          const SizedBox(height: 12),

          // Emotion
          _buildAspectRow(
            context: context,
            title: 'Emotion',
            icon: _emotionIcon,
            status: 'Positive',
            statusColor: MyAppColors.lightGreen,
            statusTextColor: MyAppColors.green,
            score: _formatScore(_calculateEmotionScore(data.emotion)),
            trend: data.emotionTrend,
            trendColor: Colors.green.shade600,
            onTap: () => context.push(
              MyRouteNames.emotionDetail,
              extra: {'data': data.emotion},
            ),
          ),
          const SizedBox(height: 12),

          // Toxicity
          _buildAspectRow(
            context: context,
            title: 'Toxicity',
            icon: _toxicityIcon,
            status: 'Neutral',
            statusColor: Colors.blue.shade200,
            statusTextColor: Colors.blue.shade700,
            score: _formatScore(_calculateToxicityScore(data.toxicity)),
            trend: data.toxicityTrend,
            trendColor: Colors.red.shade600,
            onTap: () => context.push(
              MyRouteNames.toxicityDetail,
              extra: {'data': data.toxicity},
            ),
          ),
        ],
      ),
    );
  }

  double _calculateAspectScore(SentimentData sentiment) {
    return sentiment.positive - sentiment.negative;
  }

  double _calculateToneScore(ToneData tone) {
    final positive = tone.joy + tone.surprise;
    final negative = tone.anger + tone.fear + tone.sadness + tone.disgust;
    return (positive - negative) / 2;
  }

  double _calculateEmotionScore(EmotionData emotion) {
    final positive =
        emotion.joy + emotion.love + emotion.optimism + emotion.trust;
    final negative =
        emotion.anger +
        emotion.fear +
        emotion.sadness +
        emotion.pessimism +
        emotion.disgust;
    return (positive - negative) / 4;
  }

  double _calculateToxicityScore(ToxicityData toxicity) {
    final avg =
        (toxicity.toxic +
            toxicity.severeToxic +
            toxicity.obscene +
            toxicity.threat +
            toxicity.insult +
            toxicity.identityHate) /
        6;
    return -avg; // Invert because toxicity is bad
  }
}

// Custom Icons (SVG or IconData – here using IconData with custom style)
final String _sentimentIcon = MyAssets.drama;
final String _toneIcon = MyAssets.tone;
final String _emotionIcon = MyAssets.heart;
final String _toxicityIcon = MyAssets.triangle;

// Reusable Row
Widget _buildAspectRow({
  required BuildContext context,
  required String title,
  required String icon,
  required String status,
  required Color statusColor,
  required Color statusTextColor,
  required String score,
  required double trend,
  required Color trendColor,
  required VoidCallback onTap,
}) {
  final bool isPositive = trend > 0;
  final bool isNeutral = trend == 0;

  return InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(12),
    child: Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        color: MyAppColors.white,
        border: Border.all(color: Colors.transparent),

        boxShadow: [
          BoxShadow(
            color: MyAppColors.lightGrey.withValues(alpha: 0.3),
            blurRadius: 2,
            offset: Offset(0, 2),
            spreadRadius: 2,
          ),
        ],
      ),

      child: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Row(
          children: [
            // Icon
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AnalyticsColors.primaryPurple.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Image.asset(icon),
              // icon,
            ),
            const SizedBox(width: 12),

            // Title + Status
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppStyles.body2()),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          status,
                          style: AppStyles.body3(color: statusTextColor),
                        ),
                      ),
                      SpaceW10(),
                      Text(
                        score,
                        style: AppStyles.body2(color: statusTextColor),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Score
            const SizedBox(width: 16),

            // Trend
            Column(
              children: [
                Icon(
                  isNeutral
                      ? Icons.arrow_forward
                      : (isPositive ? Icons.trending_up : Icons.trending_down),
                  size: 18,
                  color: trendColor,
                ),
                Text(
                  isNeutral
                      ? '0.00'
                      : '${isPositive ? '+' : ''}${trend.toStringAsFixed(2)}',
                  style: AppStyles.body3(color: trendColor),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

// Format score to always show 2 decimals
String _formatScore(double score) {
  return score.toStringAsFixed(2);
}
