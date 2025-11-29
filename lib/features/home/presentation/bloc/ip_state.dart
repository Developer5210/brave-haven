// ip_cubit.dart
import 'ip_cubit.dart';

// ==================== STATES ====================
abstract class IpState {}

class IpInitial extends IpState {}

class IpLoading extends IpState {}

class IpEmpty extends IpState {}

class IpError extends IpState {
  final String message;

  IpError(this.message);
}

class IpLoaded extends IpState {
  final List<ProfileCardVM> cards;

  IpLoaded(this.cards);
}
