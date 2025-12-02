// lib/features/ai_module/presentation/cubit/analytics_state.dart

import 'package:equatable/equatable.dart';

import '../../domain/entities/analytics_summary_entity.dart';

abstract class AnalyticsState extends Equatable {
  const AnalyticsState();

  @override
  List<Object?> get props => [];
}

class AnalyticsInitial extends AnalyticsState {}

class AnalyticsLoading extends AnalyticsState {}

class AnalyticsLoaded extends AnalyticsState {
  final AnalyticsSummaryEntity summary;
  final TimeFilter currentFilter;

  const AnalyticsLoaded({required this.summary, required this.currentFilter});

  @override
  List<Object?> get props => [summary, currentFilter];

  AnalyticsLoaded copyWith({
    AnalyticsSummaryEntity? summary,
    TimeFilter? currentFilter,
  }) {
    return AnalyticsLoaded(
      summary: summary ?? this.summary,
      currentFilter: currentFilter ?? this.currentFilter,
    );
  }
}

class AnalyticsError extends AnalyticsState {
  final String message;

  const AnalyticsError(this.message);

  @override
  List<Object?> get props => [message];
}

class AnalyticsEmpty extends AnalyticsState {
  final String message;

  const AnalyticsEmpty(this.message);

  @override
  List<Object?> get props => [message];
}
