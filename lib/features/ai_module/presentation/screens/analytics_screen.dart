// lib/features/ai_module/presentation/screens/analytics_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/analytics_summary_entity.dart';
import '../bloc/analytics_cubit.dart';
import '../bloc/analytics_state.dart';
import '../widgets/analytics_screen/analytics_flags_card.dart';
import '../widgets/analytics_screen/analytics_overview_card.dart';
import '../widgets/analytics_screen/analytics_patterns_card.dart';
import '../widgets/analytics_screen/analytics_reflection_card.dart';
import '../widgets/analytics_screen/time_filter_selector.dart';

class AiAnalyticsScreen extends StatefulWidget {
  final String interestProfileId;
  final String profileName;
  final List<String> redFlags; // NEW
  final List<String> greenFlags; // NEW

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
    // Load analytics on screen open with profile data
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
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.profileName),
            const Text(
              'Emotional Insights',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w300),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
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
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text(
                    'Generating insights...',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          if (state is AnalyticsError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 64,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      state.message,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 24),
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
            return RefreshIndicator(
              onRefresh: () async {
                await context.read<AiAnalyticsCubit>().refresh();
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Time filter selector
                    TimeFilterSelector(
                      currentFilter: state.currentFilter,
                      onFilterChanged: (filter) {
                        context.read<AiAnalyticsCubit>().changeFilter(filter);
                      },
                    ),

                    const SizedBox(height: 16),

                    // Message count badge
                    _buildMessageCountBadge(state.summary.messageCount),

                    const SizedBox(height: 24),

                    // Overview card
                    AnalyticsOverviewCard(
                      overview: state.summary.overview,
                      emotionalArc: state.summary.emotionalArc,
                    ),

                    const SizedBox(height: 16),

                    // Patterns card
                    if (state.summary.keyPatterns.isNotEmpty)
                      AnalyticsPatternsCard(
                        patterns: state.summary.keyPatterns,
                      ),

                    const SizedBox(height: 16),

                    // Flags card
                    AnalyticsFlagsCard(
                      concerningMoments: state.summary.concerningMoments,
                      positiveMoments: state.summary.positiveMoments,
                    ),

                    const SizedBox(height: 16),

                    // Reflection card
                    if (state.summary.gentleReflection.isNotEmpty)
                      AnalyticsReflectionCard(
                        reflection: state.summary.gentleReflection,
                      ),

                    const SizedBox(height: 32),

                    // Back to journal button
                    OutlinedButton.icon(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.chat_bubble_outline),
                      label: const Text('Back to Journal'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.all(16),
                      ),
                    ),

                    const SizedBox(height: 16),
                  ],
                ),
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildEmptyState(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.analytics_outlined, size: 80, color: Colors.grey[400]),
            const SizedBox(height: 24),
            Text(
              'No Insights Yet',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.edit_note),
              label: const Text('Start Journaling'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageCountBadge(int count) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.purple[50],
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.purple[200]!),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.message, size: 16, color: Colors.purple[700]),
          const SizedBox(width: 8),
          Text(
            '$count ${count == 1 ? 'message' : 'messages'} analyzed',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.purple[700],
            ),
          ),
        ],
      ),
    );
  }
}
