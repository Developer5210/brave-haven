// lib/features/ai_module/presentation/cubit/analytics_cubit.dart

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/analytics_summary_entity.dart';
import '../../domain/usecases/get_analytics_summary_usecase.dart';
import 'analytics_state.dart';

class AiAnalyticsCubit extends Cubit<AnalyticsState> {
  final GetAnalyticsSummaryUseCase getAnalyticsSummaryUseCase;

  AiAnalyticsCubit({required this.getAnalyticsSummaryUseCase})
    : super(AnalyticsInitial());

  String? _currentProfileId;
  String? _currentProfileName;
  List<String>? _currentRedFlags;
  List<String>? _currentGreenFlags;
  TimeFilter _currentFilter = TimeFilter.overall;

  // ========================================================================
  // LOAD ANALYTICS
  // NEW: Requires profile data
  // ========================================================================

  Future<void> loadAnalytics({
    required String interestProfileId,
    required String profileName,
    required List<String> redFlags,
    required List<String> greenFlags,
    TimeFilter? filter,
    bool forceRefresh = false,
  }) async {
    _currentProfileId = interestProfileId;
    _currentProfileName = profileName;
    _currentRedFlags = redFlags;
    _currentGreenFlags = greenFlags;

    if (filter != null) {
      _currentFilter = filter;
    }

    emit(AnalyticsLoading());

    final result = await getAnalyticsSummaryUseCase(
      param: GetAnalyticsSummaryParams(
        interestProfileId: interestProfileId,
        profileName: profileName,
        redFlags: redFlags,
        greenFlags: greenFlags,
        timeFilter: _currentFilter,
        forceRefresh: forceRefresh,
      ),
    );

    result.fold((failure) => emit(AnalyticsError(failure.message)), (summary) {
      // Check if there are no messages
      if (summary.messageCount == 0) {
        emit(
          AnalyticsEmpty(
            'No messages found for this time period. Start journaling to see insights!',
          ),
        );
      } else {
        emit(AnalyticsLoaded(summary: summary, currentFilter: _currentFilter));
      }
    });
  }

  // ========================================================================
  // CHANGE TIME FILTER
  // ========================================================================

  Future<void> changeFilter(TimeFilter newFilter) async {
    if (_currentProfileId == null ||
        _currentProfileName == null ||
        _currentRedFlags == null ||
        _currentGreenFlags == null) {
      return;
    }

    if (newFilter == _currentFilter) return;

    _currentFilter = newFilter;

    // Reload with new filter
    await loadAnalytics(
      interestProfileId: _currentProfileId!,
      profileName: _currentProfileName!,
      redFlags: _currentRedFlags!,
      greenFlags: _currentGreenFlags!,
      filter: newFilter,
    );
  }

  // ========================================================================
  // REFRESH (Force regenerate summary)
  // ========================================================================

  Future<void> refresh() async {
    if (_currentProfileId == null ||
        _currentProfileName == null ||
        _currentRedFlags == null ||
        _currentGreenFlags == null) {
      return;
    }

    await loadAnalytics(
      interestProfileId: _currentProfileId!,
      profileName: _currentProfileName!,
      redFlags: _currentRedFlags!,
      greenFlags: _currentGreenFlags!,
      forceRefresh: true,
    );
  }
}
