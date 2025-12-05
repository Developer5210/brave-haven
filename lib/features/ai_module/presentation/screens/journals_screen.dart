// lib/features/ai_module/presentation/screens/journals_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes/route_names.dart';
import '../../../../app/themes/app_colors.dart';
import '../../../../app/themes/app_spacings.dart';
import '../../../../app/themes/app_text_styles.dart';
import '../../../../core/constants/strings.dart';
import '../../../../shared/widgets/app_bar.dart';
import '../../../../shared/widgets/app_buttons.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../shared/widgets/app_error_state.dart';
import '../../../../shared/widgets/app_loading.dart';
import '../bloc/journals_cubit.dart';
import '../bloc/journals_state.dart';
import '../widgets/journals_screen/profile_tile.dart';

class MyDailyJournalProfilesScreen extends StatelessWidget {
  const MyDailyJournalProfilesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => journalsCubit()..loadProfiles(),
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBars.simple(context, title: Strings.partners),
        body: Container(
          padding: EdgeInsets.only(top: 2.0),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(32),
              topRight: Radius.circular(32),
            ),
          ),
          child: BlocConsumer<journalsCubit, JournalsState>(
            listener: (context, state) {
              if (state is JournalsError) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      state.message,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: Colors.white,
                      ),
                    ),
                    backgroundColor: AppColors.error,
                    behavior: SnackBarBehavior.floating,
                    margin: const EdgeInsets.all(16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                );
              }
            },
            builder: (context, state) {
              if (state is JournalsLoading) {
                return const AppLoadingState(message: 'Loading partners...');
              }

              if (state is JournalsError) {
                return AppErrorState(
                  title: 'Unable to Load Partners',
                  message: state.message,
                  onRetry: () => context.read<journalsCubit>().loadProfiles(),
                );
              }

              if (state is JournalsLoaded) {
                if (state.profiles.isEmpty) {
                  return _buildEmptyState(context);
                }

                return _buildProfilesList(context, state);
              }

              return _buildEmptyState(context);
            },
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: AppEmptyState(
            icon: Icons.people_outline_rounded,
            title: 'No Partners Yet',
            message: 'Add your first partner to start getting AI insights',
            infoBox: AppInfoBox(
              icon: Icons.info_outline,
              title: 'What are partners?',
              message:
                  'Partners are profiles you create to track and analyze your relationships with AI-powered insights.',
              backgroundColor: AppColors.infoLight,
              iconColor: AppColors.info,
            ),
          ),
        ),
        _buildAddButton(context),
      ],
    );
  }

  Widget _buildProfilesList(BuildContext context, JournalsLoaded state) {
    return Column(
      children: [
        // Header text
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacings.xl,
            vertical: AppSpacings.lg,
          ),
          child: Text(
            'Get AI insights on your relationships',
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ),

        // Profile list
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => context.read<journalsCubit>().loadProfiles(),
            color: AppColors.primary,
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacings.xl,
                vertical: AppSpacings.md,
              ),
              itemCount: state.profiles.length,
              cacheExtent: 500,
              itemBuilder: (context, index) {
                final profile = state.profiles[index];
                return ProfileTile(
                  key: ValueKey(profile.profileId),
                  profile: profile,
                  onTap: () => context.pushNamed(
                    MyRouteNames.aiChat,
                    extra: {
                      'interestProfileId': profile.profileId,
                      'profileName': profile.name,
                      'redFlags': <String>[],
                      'greenFlags': <String>[],
                    },
                  ),
                );
              },
            ),
          ),
        ),

        // Fixed Add Button
        _buildAddButton(context),
      ],
    );
  }

  Widget _buildAddButton(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacings.xl),
      decoration: BoxDecoration(
        color: AppColors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: AppButtons.custom(
        text: '+ Add Partner',
        onPressed: () => context.pushNamed(MyRouteNames.interestProfileEditor),
      ),
    );
  }
}
