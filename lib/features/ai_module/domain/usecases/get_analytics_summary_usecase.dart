// lib/features/ai_module/domain/usecases/get_analytics_summary_usecase.dart

import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/analytics_summary_entity.dart';
import '../repositories/analytics_repository.dart';

class GetAnalyticsSummaryUseCase
    implements
        MyUseCase<
          Either<Failure, AnalyticsSummaryEntity>,
          GetAnalyticsSummaryParams
        > {
  final AnalyticsRepository repository;

  GetAnalyticsSummaryUseCase(this.repository);

  @override
  Future<Either<Failure, AnalyticsSummaryEntity>> call({
    required GetAnalyticsSummaryParams param,
  }) {
    return repository.getAnalyticsSummary(
      interestProfileId: param.interestProfileId,
      profileName: param.profileName,
      redFlags: param.redFlags,
      greenFlags: param.greenFlags,
      timeFilter: param.timeFilter,
      forceRefresh: param.forceRefresh,
    );
  }
}

class GetAnalyticsSummaryParams {
  final String interestProfileId;
  final String profileName; // NEW
  final List<String> redFlags; // NEW
  final List<String> greenFlags; // NEW
  final TimeFilter timeFilter;
  final bool forceRefresh;

  GetAnalyticsSummaryParams({
    required this.interestProfileId,
    required this.profileName,
    required this.redFlags,
    required this.greenFlags,
    required this.timeFilter,
    this.forceRefresh = false,
  });
}
