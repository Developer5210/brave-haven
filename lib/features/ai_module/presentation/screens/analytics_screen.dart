import 'package:app/shared/widgets/app_bar.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/themes/app_colors.dart';
import '../../../../app/themes/app_spacings.dart';
import '../../../../app/themes/app_text_styles.dart';
import '../../../../shared/widgets/app_buttons.dart';
import '../../../../shared/widgets/app_tab_bar.dart';
import '../../domain/entities/analytics_summary_entity.dart';
import '../bloc/analytics_cubit.dart';
import '../bloc/analytics_state.dart';
import '../widgets/analytics_screen/analytics_flags_card.dart';
import '../widgets/analytics_screen/analytics_overview_card.dart';
import '../widgets/analytics_screen/analytics_patterns_card.dart';
import '../widgets/analytics_screen/analytics_reflection_card.dart';

class AiAnalyticsScreen extends StatefulWidget {
  final String interestProfileId;
  final String profileName;
  final List<String> redFlags;
  final List<String> greenFlags;

  const AiAnalyticsScreen({
    Key? key,
    required this.interestProfileId,
    required this.profileName,
    required this.redFlags,
    required this.greenFlags,
  }) : super(key: key);

  @override
  State<AiAnalyticsScreen> createState() => _AiAnalyticsScreenState();
}

class _AiAnalyticsScreenState extends State<AiAnalyticsScreen> {
  @override
  void initState() {
    super.initState();
    context.read<AiAnalyticsCubit>().loadAnalytics(
      interestProfileId: widget.interestProfileId,
      profileName: widget.profileName,
      redFlags: widget.redFlags,
      greenFlags: widget.greenFlags,
      filter: TimeFilter.overall,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBars.simple(
        context,
        title: widget.profileName,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: AppButtons.icon(
              isCircle: false,
              icon: CupertinoIcons.refresh,
              onPressed: () => context.read<AiAnalyticsCubit>().refresh(),
            ),
          ),
        ],
      ),
      body: BlocBuilder<AiAnalyticsCubit, AnalyticsState>(
        builder: (context, state) {
          if (state is AnalyticsLoading) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: AppColors.primary),
                  const SizedBox(height: AppSpacings.lg),
                  Text(
                    'Generating insights...',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            );
          }

          if (state is AnalyticsError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacings.xxxl),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(AppSpacings.xl),
                      decoration: BoxDecoration(
                        color: AppColors.errorLight,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.error_outline,
                        size: 48,
                        color: AppColors.error,
                      ),
                    ),
                    const SizedBox(height: AppSpacings.xl),
                    Text(
                      'Oops! Something went wrong',
                      style: AppTextStyles.h3,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacings.sm),
                    Text(
                      state.message,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.bodyMedium,
                    ),
                    const SizedBox(height: AppSpacings.xxl),
                    ElevatedButton.icon(
                      onPressed: () {
                        context.read<AiAnalyticsCubit>().loadAnalytics(
                          interestProfileId: widget.interestProfileId,
                          profileName: widget.profileName,
                          redFlags: widget.redFlags,
                          greenFlags: widget.greenFlags,
                        );
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text('Try Again'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacings.xl,
                          vertical: AppSpacings.md,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          if (state is AnalyticsEmpty) {
            return _buildEmptyState(state.message);
          }

          if (state is AnalyticsLoaded) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Time filter selector
                AppTabBar(
                  selectedValue: state.currentFilter.toDisplayString(),
                  values: TimeFilter.values
                      .map((f) => f.toDisplayString())
                      .toList(),
                  onChanged: (value) {
                    final filter = TimeFilter.values.firstWhere(
                      (f) => f.toDisplayString() == value,
                    );
                    context.read<AiAnalyticsCubit>().changeFilter(filter);
                  },
                ),

                SizedBox(height: 20),

                Expanded(
                  child: Container(
                    padding: EdgeInsets.only(top: 1.0),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(32),
                        topRight: Radius.circular(32),
                      ),
                    ),
                    child: RefreshIndicator(
                      onRefresh: () async {
                        await context.read<AiAnalyticsCubit>().refresh();
                      },
                      color: AppColors.primary,
                      child: ListView(
                        padding: EdgeInsets.symmetric(
                          vertical: 16.0,
                          horizontal: 25.0,
                        ),
                        children: [
                          // Message count badge
                          _buildMessageBadge(state.summary.messageCount),

                          const SizedBox(height: AppSpacings.lg),

                          // Overview card
                          AnalyticsOverviewCard(
                            overview: state.summary.overview,
                            emotionalArc: state.summary.emotionalArc,
                          ),

                          const SizedBox(height: AppSpacings.lg),

                          // Patterns card
                          if (state.summary.keyPatterns.isNotEmpty)
                            AnalyticsPatternsCard(
                              patterns: state.summary.keyPatterns,
                            ),

                          if (state.summary.keyPatterns.isNotEmpty)
                            const SizedBox(height: AppSpacings.lg),

                          // Flags card
                          AnalyticsFlagsCard(
                            concerningMoments: state.summary.concerningMoments,
                            positiveMoments: state.summary.positiveMoments,
                          ),

                          const SizedBox(height: AppSpacings.lg),

                          // Reflection card
                          if (state.summary.gentleReflection.isNotEmpty)
                            AnalyticsReflectionCard(
                              reflection: state.summary.gentleReflection,
                            ),

                          const SizedBox(height: AppSpacings.lg),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildMessageBadge(int count) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.messageBadge,
        borderRadius: BorderRadius.circular(32),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.chat_bubble_outline, size: 18, color: AppColors.primary),
          const SizedBox(width: 8),
          Text(
            '$count ${count == 1 ? 'message' : 'messages'} analyzed',
            style: AppTextStyles.caption.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String message) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacings.xxxl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacings.xxl),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.analytics_outlined,
                size: 64,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: AppSpacings.xxl),
            Text(
              'No Insights Yet',
              style: AppTextStyles.h2,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacings.md),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacings.xxxl),
            ElevatedButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.edit_note),
              label: const Text('Start Journaling'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacings.xxl,
                  vertical: AppSpacings.md,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
