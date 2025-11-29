import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/strings.dart';
import '../../../../shared/widgets/app_bar.dart';
import '../../../../shared/widgets/sheet_card.dart';
import '../bloc/interest_profiles_cubit.dart';
import '../widgets/empty_profiles_state.dart';
import '../widgets/error_profiles_state.dart';
import '../widgets/profile_list.dart';

class MyDailyJournalProfilesScreen extends StatelessWidget {
  const MyDailyJournalProfilesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => InterestProfilesCubit()..loadProfiles(),
      child: Scaffold(
        appBar: AppBarWidget(title: Strings.dailyJournal),
        body: SheetCard(
          child: BlocConsumer<InterestProfilesCubit, InterestProfilesState>(
            listener: (context, state) {
              if (state is InterestProfilesError) {
                _showSnackBar(context, state.message, isError: true);
              }
            },
            builder: (context, state) {
              if (state is InterestProfilesLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              if (state is InterestProfilesError) {
                return ErrorProfilesState(
                  message: state.message,
                  onRetry: () =>
                      context.read<InterestProfilesCubit>().loadProfiles(),
                );
              }

              if (state is InterestProfilesLoaded) {
                if (state.profiles.isEmpty) {
                  return EmptyProfilesState(
                    onRefresh: () =>
                        context.read<InterestProfilesCubit>().loadProfiles(),
                  );
                }

                return ProfileList(
                  profiles: state.profiles,
                  onRefresh: () =>
                      context.read<InterestProfilesCubit>().loadProfiles(),
                );
              }

              return EmptyProfilesState(
                onRefresh: () =>
                    context.read<InterestProfilesCubit>().loadProfiles(),
              );
            },
          ),
        ),
      ),
    );
  }

  void _showSnackBar(
    BuildContext context,
    String message, {
    bool isError = false,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: isError ? Colors.red : Colors.black87,
      ),
    );
  }
}
