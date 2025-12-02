// ip_cubit.dart
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/service_locator.dart';
import '../../../interest_profiles/domain/usecases/interest_profile_usecases.dart';
import 'ip_state.dart';

// ==================== VIEW MODEL ====================
class ProfileCardVM {
  final String profileId;
  final String? imageUrl;
  final String? imageLocalPath;
  final String name;
  final int greenCount;
  final int neutralCount;
  final int redCount;
  final bool isPositive;
  final int? percent; // Nullable now
  final int totalCount; // NEW: Total message count

  ProfileCardVM({
    required this.profileId,
    required this.imageUrl,
    required this.imageLocalPath,
    required this.name,
    required this.greenCount,
    required this.neutralCount,
    required this.redCount,
    required this.isPositive,
    required this.percent,
    required this.totalCount,
  });
}

// ==================== CUBIT ====================
class InterestProfilesCubit extends Cubit<IpState> {
  InterestProfilesCubit() : super(IpInitial());

  Future<void> loadAll() async {
    emit(IpLoading());

    try {
      final profilesResult = await sl<GetAllInterestProfilesUseCase>().call(
        param: null,
      );

      await profilesResult.fold((error) async => emit(IpError(error.message)), (
        profiles,
      ) async {
        if (profiles.isEmpty) {
          emit(IpEmpty());
          return;
        }

        final cards = <ProfileCardVM>[];

        for (final profile in profiles) {
          // final messagesResult = await sl<MyGetAllAiMessageByProfileUC>().call(
          //   param: profile.profileId,
          // );
          //
          // await messagesResult.fold(
          //   (error) {
          //     cards.add(
          //       ProfileCardVM(
          //         profileId: profile.profileId,
          //         imageUrl: profile.imageUrl,
          //         imageLocalPath: profile.imageLocalPath,
          //         name: profile.name,
          //         greenCount: 0,
          //         neutralCount: 0,
          //         redCount: 0,
          //         isPositive: true,
          //         percent: null,
          //         totalCount: 0,
          //       ),
          //     );
          //   },
          //   (messages) {
          //     if (messages.isEmpty) {
          //       cards.add(
          //         ProfileCardVM(
          //           profileId: profile.profileId,
          //           imageUrl: profile.imageUrl,
          //           imageLocalPath: profile.imageLocalPath,
          //           name: profile.name,
          //           greenCount: 0,
          //           neutralCount: 0,
          //           redCount: 0,
          //           isPositive: true,
          //           percent: null,
          //           totalCount: 0,
          //         ),
          //       );
          //     } else {
          //       final analysis = _calculateAnalysis(messages);
          //
          //       cards.add(
          //         ProfileCardVM(
          //           profileId: profile.profileId,
          //           imageUrl: profile.imageUrl,
          //           imageLocalPath: profile.imageLocalPath,
          //           name: profile.name,
          //           greenCount: analysis['greenCount']!,
          //           neutralCount: analysis['neutralCount']!,
          //           redCount: analysis['redCount']!,
          //           isPositive: analysis['isPositive']! == 1,
          //           percent: analysis['percent'],
          //           totalCount: analysis['totalCount']!,
          //         ),
          //       );
          //     }
          //   },
          // );
        }

        emit(IpLoaded(cards));
      });
    } catch (e) {
      emit(IpError('Failed to load profiles: $e'));
    }
  }

  Map<String, int?> _calculateAnalysis(List<dynamic> messages) {
    int greenCount = 0;
    int neutralCount = 0;
    int redCount = 0;

    double totalOverallScore = 0.0;
    int validMessages = 0;

    for (final message in messages) {
      final overallScore =
          message.response.overallAnalysis.finalOverall as double;

      totalOverallScore += overallScore;
      validMessages++;

      // Flag categorization based on finalOverall with threshold 0.10
      if (overallScore > 0.10) {
        greenCount++;
      } else if (overallScore < -0.10) {
        redCount++;
      } else {
        neutralCount++;
      }
    }

    final totalCount = greenCount + neutralCount + redCount;
    final avgOverall = validMessages > 0
        ? totalOverallScore / validMessages
        : 0.0;
    final isPositive = avgOverall > 0.10;

    // Only show percentage if total count >= 10
    final int? percent = totalCount >= 10
        ? (((avgOverall + 1) / 2) * 100).round().clamp(0, 100)
        : null;

    return {
      'greenCount': greenCount,
      'neutralCount': neutralCount,
      'redCount': redCount,
      'isPositive': isPositive ? 1 : 0,
      'percent': percent,
      'totalCount': totalCount,
    };
  }
}
