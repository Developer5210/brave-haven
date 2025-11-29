// lib/features/trusted_contacts/presentation/pages/trusted_contacts_list_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes/route_names.dart';
import '../../../../app/themes/colors.dart';
import '../../../../core/constants/strings.dart';
import '../../../../core/service_locator.dart';
import '../../../../shared/widgets/button.dart';
import '../../domain/entities/trusted_contact_entity.dart';
import '../cubit/trusted_contacts_cubit.dart';
import '../cubit/trusted_contacts_state.dart';
import '../widgets/confirm_delete_dialog.dart';
import '../widgets/contact_card.dart';
import '../widgets/empty_contacts_view.dart';
import '../widgets/error_view.dart';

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
          child: BlocConsumer<TrustedContactsCubit, TrustedContactsState>(
            listener: (context, state) {
              if (state is TrustedContactsError) {
                _showErrorSnackbar(context, state.message);
              }
            },
            builder: (context, state) {
              if (state is TrustedContactsLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              if (state is TrustedContactsError) {
                return ErrorView(
                  message: state.message,
                  onRetry: () => context.read<TrustedContactsCubit>().refresh(),
                );
              }

              if (state is TrustedContactsLoaded) {
                if (state.contacts.isEmpty) {
                  return EmptyContactsView(
                    onAddContact: () => _navigateToEditor(context),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () =>
                      context.read<TrustedContactsCubit>().refresh(),
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                    itemCount: state.contacts.length,
                    itemBuilder: (context, index) {
                      final contact = state.contacts[index];
                      return ContactCard(
                        contact: contact,
                        onEdit: () =>
                            _navigateToEditor(context, contact: contact),
                        onDelete: () =>
                            _confirmDelete(context, contact.contactId),
                      );
                    },
                  ),
                );
              }

              return EmptyContactsView(
                onAddContact: () => _navigateToEditor(context),
              );
            },
          ),
        ),
        _AddContactButton(onPressed: () => _navigateToEditor(context)),
      ],
    );
  }

  Future<void> _navigateToEditor(
    BuildContext context, {
    TrustedContactEntity? contact,
  }) async {
    final result = await context.pushNamed<TrustedContactEntity?>(
      MyRouteNames.trustedEditorScreen,
      extra: {'contact': contact},
    );

    // If a contact entity was returned, it means save was successful
    if (result != null && context.mounted) {
      contact == null
          ? context.read<TrustedContactsCubit>().saveContact(result)
          : context.read<TrustedContactsCubit>().updateContact(result);
    }
  }

  Future<void> _confirmDelete(BuildContext context, String contactId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => const ConfirmDeleteDialog(),
    );

    if (confirmed == true && context.mounted) {
      context.read<TrustedContactsCubit>().deleteContact(contactId);
    }
  }

  void _showErrorSnackbar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: MyAppColors.red,
      ),
    );
  }
}

class _AddContactButton extends StatelessWidget {
  final VoidCallback onPressed;

  const _AddContactButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: MyButtons.basic(onPressed: onPressed, title: Strings.addTrusted),
    );
  }
}
