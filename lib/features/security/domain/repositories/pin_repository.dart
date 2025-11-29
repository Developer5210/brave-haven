// lib/features/security/domain/repositories/pin_repository.dart
import '../../../../core/errors/error.dart';

abstract class PinRepository {
  Future<MyError?> saveOriginalPin(String pin);

  Future<String?> getOriginalPin();

  Future<MyError?> saveStealthPin(String pin);

  Future<String?> getStealthPin();

  Future<bool> arePinsExist();

  Future<MyError?> deleteOriginalPin();

  Future<MyError?> deleteStealthPin();
}
