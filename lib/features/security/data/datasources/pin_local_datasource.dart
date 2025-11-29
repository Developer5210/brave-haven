// lib/features/security/data/datasources/pin_local_datasource.dart
import '../../../../core/errors/error.dart';

abstract class PinLocalDatasource {
  Future<MyError?> saveOriginalPin(String pin);

  Future<String?> getOriginalPin();

  Future<MyError?> saveStealthPin(String pin);

  Future<String?> getStealthPin();

  Future<MyError?> deleteOriginalPin();

  Future<MyError?> deleteStealthPin();

  Future<bool> arePinsExist();
}
