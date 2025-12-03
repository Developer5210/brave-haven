import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/strings.dart';
import '../../../../shared/widgets/app_bar.dart';
import '../../../../shared/widgets/sheet_card.dart';
import '../bloc/journals_cubit.dart';
import '../bloc/journals_state.dart';
import '../widgets/journals_screen/empty_profiles_state.dart';
import '../widgets/journals_screen/error_profiles_state.dart';
import '../widgets/journals_screen/profile_list.dart';

class MyDailyJournalProfilesScreen extends StatelessWidget {
  const MyDailyJournalProfilesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => journalsCubit()..loadProfiles(),
      child: Scaffold(
        appBar: AppBarWidget(title: Strings.dailyJournal),
        body: SheetCard(
          child: BlocConsumer<journalsCubit, JournalsState>(
            listener: (context, state) {
              if (state is JournalsError) {
                _showSnackBar(context, state.message, isError: true);
              }
            },
            builder: (context, state) {
              if (state is JournalsLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              if (state is JournalsError) {
                return ErrorProfilesState(
                  message: state.message,
                  onRetry: () => context.read<journalsCubit>().loadProfiles(),
                );
              }

              if (state is JournalsLoaded) {
                if (state.profiles.isEmpty) {
                  return EmptyProfilesState(
                    onRefresh: () =>
                        context.read<journalsCubit>().loadProfiles(),
                  );
                }

                return ProfileList(
                  profiles: state.profiles,
                  onRefresh: () => context.read<journalsCubit>().loadProfiles(),
                );
              }

              return EmptyProfilesState(
                onRefresh: () => context.read<journalsCubit>().loadProfiles(),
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
