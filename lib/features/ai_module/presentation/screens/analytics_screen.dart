import 'package:app/shared/widgets/ai_module/app_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/themes/ai_module_colors.dart';
import '../../../../app/themes/ai_module_spacings.dart';
import '../../../../app/themes/ai_module_text_styles.dart';
import '../../../../shared/widgets/ai_module/tab_bar.dart';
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
      backgroundColor: AiModuleColors.background,
      appBar: MyAppBars.simple(
        context,
        title: widget.profileName,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AiModuleColors.primary),
            onPressed: () {
              context.read<AiAnalyticsCubit>().refresh();
            },
            tooltip: 'Refresh',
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
                  CircularProgressIndicator(color: AiModuleColors.primary),
                  const SizedBox(height: AiModuleSpacings.lg),
                  Text(
                    'Generating insights...',
                    style: AiModuleTextStyles.bodyMedium.copyWith(
                      color: AiModuleColors.textSecondary,
                    ),
                  ),
                ],
              ),
            );
          }

          if (state is AnalyticsError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(AiModuleSpacings.xxxl),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(AiModuleSpacings.xl),
                      decoration: BoxDecoration(
                        color: AiModuleColors.errorLight,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.error_outline,
                        size: 48,
                        color: AiModuleColors.error,
                      ),
                    ),
                    const SizedBox(height: AiModuleSpacings.xl),
                    Text(
                      'Oops! Something went wrong',
                      style: AiModuleTextStyles.h3,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AiModuleSpacings.sm),
                    Text(
                      state.message,
                      textAlign: TextAlign.center,
                      style: AiModuleTextStyles.bodyMedium,
                    ),
                    const SizedBox(height: AiModuleSpacings.xxl),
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
                        backgroundColor: AiModuleColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AiModuleSpacings.xl,
                          vertical: AiModuleSpacings.md,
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
                CustomSegmentedControl(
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
                    padding: EdgeInsets.only(top: 2.0),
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
                      color: AiModuleColors.primary,
                      child: ListView(
                        padding: EdgeInsets.symmetric(
                          vertical: 16.0,
                          horizontal: 25.0,
                        ),
                        children: [
                          // Message count badge
                          _buildMessageBadge(state.summary.messageCount),

                          const SizedBox(height: AiModuleSpacings.lg),

                          // Overview card
                          AnalyticsOverviewCard(
                            overview: state.summary.overview,
                            emotionalArc: state.summary.emotionalArc,
                          ),

                          const SizedBox(height: AiModuleSpacings.lg),

                          // Patterns card
                          if (state.summary.keyPatterns.isNotEmpty)
                            AnalyticsPatternsCard(
                              patterns: state.summary.keyPatterns,
                            ),

                          if (state.summary.keyPatterns.isNotEmpty)
                            const SizedBox(height: AiModuleSpacings.lg),

                          // Flags card
                          AnalyticsFlagsCard(
                            concerningMoments: state.summary.concerningMoments,
                            positiveMoments: state.summary.positiveMoments,
                          ),

                          const SizedBox(height: AiModuleSpacings.lg),

                          // Reflection card
                          if (state.summary.gentleReflection.isNotEmpty)
                            AnalyticsReflectionCard(
                              reflection: state.summary.gentleReflection,
                            ),

                          const SizedBox(height: AiModuleSpacings.lg),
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
        color: AiModuleColors.messageBadgeBg,
        borderRadius: BorderRadius.circular(32),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.chat_bubble_outline,
            size: 18,
            color: AiModuleColors.messageBadgeText,
          ),
          const SizedBox(width: 8),
          Text(
            '$count ${count == 1 ? 'message' : 'messages'} analyzed',
            style: AiModuleTextStyles.caption.copyWith(
              color: AiModuleColors.messageBadgeText,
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
        padding: const EdgeInsets.all(AiModuleSpacings.xxxl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(AiModuleSpacings.xxl),
              decoration: BoxDecoration(
                color: AiModuleColors.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.analytics_outlined,
                size: 64,
                color: AiModuleColors.primary,
              ),
            ),
            const SizedBox(height: AiModuleSpacings.xxl),
            Text(
              'No Insights Yet',
              style: AiModuleTextStyles.h2,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AiModuleSpacings.md),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AiModuleTextStyles.bodyMedium.copyWith(
                color: AiModuleColors.textSecondary,
              ),
            ),
            const SizedBox(height: AiModuleSpacings.xxxl),
            ElevatedButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.edit_note),
              label: const Text('Start Journaling'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AiModuleColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: AiModuleSpacings.xxl,
                  vertical: AiModuleSpacings.md,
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
