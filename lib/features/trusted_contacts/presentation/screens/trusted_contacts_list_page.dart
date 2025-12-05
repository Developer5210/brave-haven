// lib/features/trusted_contacts/presentation/pages/trusted_contacts_list_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes/route_names.dart';
import '../../../../app/themes/app_colors.dart';
import '../../../../app/themes/app_spacings.dart';
import '../../../../app/themes/app_text_styles.dart';
import '../../../../core/service_locator.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../shared/widgets/app_error_state.dart';
import '../../../../shared/widgets/app_loading.dart';
import '../../../../shared/widgets/app_snackbar.dart';
import '../../domain/entities/trusted_contact_entity.dart';
import '../cubit/trusted_contacts_cubit.dart';
import '../cubit/trusted_contacts_state.dart';
import '../widgets/trusted_contact_card.dart';
import 'trusted_contact_editor_screen.dart';

class TrustedContactsListPage extends StatelessWidget {
  const TrustedContactsListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<TrustedContactsCubit>()..loadAllContacts(),
      child: const _TrustedContactsView(),
    );
  }
}

class _TrustedContactsView extends StatelessWidget {
  const _TrustedContactsView();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              // color: AppColors.background,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(32),
                topRight: Radius.circular(32),
              ),
            ),
            child: BlocConsumer<TrustedContactsCubit, TrustedContactsState>(
              listener: (context, state) {
                if (state is TrustedContactsError) {
                  AppSnackbar.error(context, state.message);
                }
              },
              builder: (context, state) {
                if (state is TrustedContactsLoading) {
                  return const AppLoadingState(
                    message: 'Loading trusted contacts...',
                  );
                }

                if (state is TrustedContactsError) {
                  return AppErrorState(
                    title: 'Unable to Load Contacts',
                    message: state.message,
                    onRetry: () =>
                        context.read<TrustedContactsCubit>().refresh(),
                  );
                }

                if (state is TrustedContactsLoaded) {
                  if (state.contacts.isEmpty) {
                    return _buildEmptyState(context);
                  }

                  return _buildContactsList(context, state.contacts);
                }

                return _buildEmptyState(context);
              },
            ),
          ),
        ),
        _buildAddButton(context),
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return AppEmptyState(
      icon: Icons.verified_user_outlined,
      title: 'No Trusted Contacts',
      message: 'Add someone you trust to receive your emergency alerts.',
      infoBox: AppInfoBox(
        icon: Icons.info_outline,
        title: 'Why add trusted contacts?',
        message:
            'They will receive your SOS alerts with your location and profile information in emergencies.',
        backgroundColor: AppColors.infoLight,
        iconColor: AppColors.info,
      ),
    );
  }

  Widget _buildContactsList(
    BuildContext context,
    List<TrustedContactEntity> contacts,
  ) {
    return Column(
      children: [
        // Header text
        Padding(
          padding: const EdgeInsets.all(AppSpacings.xl),
          child: Text(
            'Select up to 3 people who can receive your alerts.',
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ),

        // Contacts list
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => context.read<TrustedContactsCubit>().refresh(),
            color: AppColors.primary,
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacings.xl,
                vertical: AppSpacings.sm,
              ),
              itemCount: contacts.length,
              itemBuilder: (context, index) {
                final contact = contacts[index];
                return TrustedContactCard(
                  contact: contact,
                  onTap: () => _navigateToEditor(context, contact: contact),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAddButton(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacings.xl),
      decoration: BoxDecoration(
        // color: AppColors.background,
        // boxShadow: [
        //   BoxShadow(
        //     color: Colors.black.withOpacity(0.05),
        //     blurRadius: 10,
        //     offset: const Offset(0, -2),
        //   ),
        // ],
      ),
      child: SafeArea(
        child: SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: () => _navigateToEditor(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.add, size: 24),
                const SizedBox(width: 8),
                Text(
                  'Add Contact',
                  style: AppTextStyles.button.copyWith(
                    color: Colors.white,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _navigateToEditor(
    BuildContext context, {
    TrustedContactEntity? contact,
  }) async {
    final result = await context.pushNamed<ContactEditorResult?>(
      MyRouteNames.trustedEditorScreen,
      extra: {'contact': contact},
    );

    if (result != null && context.mounted) {
      if (result.isDeleted && contact != null) {
        // Handle deletion
        context.read<TrustedContactsCubit>().deleteContact(contact.contactId);
      } else if (result.contact != null) {
        // Handle save/update
        contact == null
            ? context.read<TrustedContactsCubit>().saveContact(result.contact!)
            : context.read<TrustedContactsCubit>().updateContact(
                result.contact!,
              );
      }
    }
  }
}
