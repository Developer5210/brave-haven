// lib/features/trusted_contacts/presentation/cubit/trusted_contacts_cubit.dart

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/trusted_contact_entity.dart';
import '../../domain/usecases/trusted_contacts_usecases.dart';
import 'trusted_contacts_state.dart';

class TrustedContactsCubit extends Cubit<TrustedContactsState> {
  final GetAllTrustedContactsUseCase getAllUseCase;
  final SaveTrustedContactUseCase saveUseCase;
  final UpdateTrustedContactUseCase updateUseCase;
  final DeleteTrustedContactUseCase deleteUseCase;

  TrustedContactsCubit({
    required this.getAllUseCase,
    required this.saveUseCase,
    required this.updateUseCase,
    required this.deleteUseCase,
  }) : super(TrustedContactsInitial());

  // ==================== Load All Contacts ====================

  Future<void> loadAllContacts() async {
    emit(TrustedContactsLoading());

    final result = await getAllUseCase(param: null);

    result.fold(
      (error) => emit(TrustedContactsError(error.message)),
      (contacts) => emit(TrustedContactsLoaded(contacts)),
    );
  }

  // ==================== Save Contact ====================

  Future<void> saveContact(TrustedContactEntity contact) async {
    emit(TrustedContactsLoading());

    final result = await saveUseCase(param: contact);

    await result.fold(
      (error) async {
        emit(TrustedContactsError(error.message));
      },
      (_) async {
        await loadAllContacts();
      },
    );
  }

  // ==================== Update Contact ====================

  Future<void> updateContact(TrustedContactEntity contact) async {
    emit(TrustedContactsLoading());

    final result = await updateUseCase(param: contact);

    await result.fold(
      (error) async {
        emit(TrustedContactsError(error.message));
      },
      (_) async {
        await loadAllContacts();
      },
    );
  }

  // ==================== Delete Contact ====================

  Future<void> deleteContact(String contactId) async {
    emit(TrustedContactsLoading());

    final result = await deleteUseCase(param: contactId);

    await result.fold(
      (error) async {
        emit(TrustedContactsError(error.message));
      },
      (_) async {
        await loadAllContacts();
      },
    );
  }

  // ==================== Refresh ====================

  Future<void> refresh() async {
    await loadAllContacts();
  }
}
