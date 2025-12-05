import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes/route_names.dart';
import '../../../../app/themes/colors.dart';
import '../../../../app/themes/text_styles.dart';
import '../../../../core/constants/strings.dart';
import '../../../../core/service_locator.dart';
import '../../../../shared/widgets/app_buttons.dart';
import '../../../../shared/widgets/app_confirm_dialog.dart';
import '../../../../shared/widgets/spaces.dart';
import '../../domain/entities/interest_profile_entity.dart';
import '../bloc/interest_profile_cubit.dart';
import '../bloc/interest_profile_state.dart';
import '../widgets/interest_profile_card.dart';

class MyInterestProfilesPage extends StatelessWidget {
  const MyInterestProfilesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<InterestProfileCubit>(
      create: (context) => sl<InterestProfileCubit>()..loadProfiles(),
      child: const _InterestProfilesContent(),
    );
  }
}

class _InterestProfilesContent extends StatelessWidget {
  const _InterestProfilesContent();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: BlocConsumer<InterestProfileCubit, InterestProfileState>(
            listener: (context, state) {
              // Show success messages
              if (state is InterestProfileSaved) {
                _snack(context, state.message);
              }

              if (state is InterestProfileDeleted) {
                _snack(context, state.message);
              }

              // Show error messages
              if (state is InterestProfileError) {
                _snack(context, state.message, isError: true);
              }
            },
            builder: (context, state) {
              // Show loading for initial load
              if (state is InterestProfileLoading) {
                return const _CenteredLoader();
              }

              // Show loading overlay for save/delete operations
              if (state is InterestProfileSaving ||
                  state is InterestProfileDeleting) {
                return Stack(
                  children: [
                    _buildProfileList(context, state),
                    Container(
                      color: Colors.black26,
                      child: const Center(child: CircularProgressIndicator()),
                    ),
                  ],
                );
              }

              // Show loaded profiles
              if (state is InterestProfileLoaded) {
                return _buildProfileList(context, state);
              }

              // For Initial, Saved, Deleted states - show empty
              return _Empty(onCreate: () => _openAddEdit(context));
            },
          ),
        ),
        SpaceH20(),

        Padding(
          padding: const EdgeInsets.only(left: 20.0, right: 20, bottom: 20),
          child: AppButtons.custom(
            text: Strings.addPartnerProfile,
            onPressed: () => _openAddEdit(context),
          ),
        ),
      ],
    );
  }

  Widget _buildProfileList(BuildContext context, InterestProfileState state) {
    List<InterestProfileEntity> list = [];

    // Extract profiles from different states
    if (state is InterestProfileLoaded) {
      list = state.profiles;
    } else if (state is InterestProfileSaving ||
        state is InterestProfileDeleting) {
      // Try to get the last loaded list from the cubit's previous state
      final cubit = context.read<InterestProfileCubit>();
      final currentState = cubit.state;
      if (currentState is InterestProfileLoaded) {
        list = currentState.profiles;
      }
    }

    if (list.isEmpty) {
      return _Empty(onCreate: () => _openAddEdit(context));
    }

    return RefreshIndicator(
      onRefresh: () async {
        final completer = Completer<void>();

        // Listen for the next non-loading state
        final subscription = context
            .read<InterestProfileCubit>()
            .stream
            .firstWhere((s) => s is! InterestProfileLoading)
            .then((_) {
              if (!completer.isCompleted) {
                completer.complete();
              }
            });

        // Trigger reload
        context.read<InterestProfileCubit>().loadProfiles();

        // Wait for completion
        await completer.future;
        // ignore: unused_local_variable
        final _ = subscription;
      },
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        itemCount: list.length,
        itemBuilder: (contextC, i) => InterestProfileCard(
          data: list[i],
          onView: () => _openView(context, list[i]),
          onEdit: () => _openAddEdit(context, existing: list[i]),
          onDelete: () => _confirmDelete(context, list[i].profileId),
        ),
      ),
    );
  }

  // ====================== Dialogs / Actions ======================
  Future<void> _openAddEdit(
    BuildContext context, {
    InterestProfileEntity? existing,
  }) async {
    final result = await context.pushNamed<InterestProfileEntity?>(
      MyRouteNames.interestProfileEditor,
      extra: {'interestProfile': existing},
    );
    if (result != null && context.mounted) {
      final cubit = context.read<InterestProfileCubit>();
      existing == null
          ? await cubit.saveProfile(result)
          : await cubit.updateProfile(result);
    }
  }

  Future<void> _openView(
    BuildContext context,
    InterestProfileEntity profile,
  ) async {
    await context.pushNamed(
      MyRouteNames.interestProfileView,
      extra: {'interestProfile': profile},
    );
  }

  Future<void> _confirmDelete(BuildContext context, String profileId) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => ConfirmDialog(
        title: 'Delete Interest Profile',
        message: 'Do you want to delete this Interest Profile?',
        confirmText: 'Delete',
        confirmColor: Colors.red,
        onConfirm: () {},
      ),
    );

    if (ok != true || !context.mounted) return;

    context.read<InterestProfileCubit>().deleteProfile(profileId);
  }

  void _snack(BuildContext context, String msg, {bool isError = false}) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        behavior: SnackBarBehavior.floating,
        backgroundColor: isError ? Colors.red : Colors.black87,
      ),
    );
  }
}

// ====================== Widgets ======================

class _CenteredLoader extends StatelessWidget {
  const _CenteredLoader();

  @override
  Widget build(BuildContext context) =>
      const Center(child: CircularProgressIndicator());
}

class _Empty extends StatelessWidget {
  final VoidCallback onCreate;

  const _Empty({required this.onCreate});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.person_2_outlined,
              size: 55,
              color: MyAppColors.themeGrey,
            ),
            const SizedBox(height: 12),
            Text('No profile(s) yet', style: AppStyles.subHeading()),
            const SizedBox(height: 8),
            Text(
              'Create your first interest profile to get started.',
              textAlign: TextAlign.center,
              style: AppStyles.body2(color: MyAppColors.textGrey),
            ),
          ],
        ),
      ),
    );
  }
}
