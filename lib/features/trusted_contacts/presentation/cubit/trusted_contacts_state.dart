// lib/features/trusted_contacts/presentation/cubit/trusted_contacts_state.dart
import '../../domain/entities/trusted_contact_entity.dart';

abstract class TrustedContactsState {}

class TrustedContactsInitial extends TrustedContactsState {}

class TrustedContactsLoading extends TrustedContactsState {}

class TrustedContactsLoaded extends TrustedContactsState {
  final List<TrustedContactEntity> contacts;

  TrustedContactsLoaded(this.contacts);
}

class TrustedContactsError extends TrustedContactsState {
  final String message;

  TrustedContactsError(this.message);
}
