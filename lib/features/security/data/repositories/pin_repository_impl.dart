// lib/features/security/data/repositories/pin_repository_impl.dart
import '../../../../core/errors/error.dart';
import '../../domain/repositories/pin_repository.dart';
import '../datasources/pin_local_datasource.dart';

class PinRepositoryImpl implements PinRepository {
  final PinLocalDatasource _datasource;

  PinRepositoryImpl(this._datasource);

  @override
  Future<MyError?> saveOriginalPin(String pin) {
    return _datasource.saveOriginalPin(pin);
  }

  @override
  Future<String?> getOriginalPin() {
    return _datasource.getOriginalPin();
  }

  @override
  Future<MyError?> saveStealthPin(String pin) {
    return _datasource.saveStealthPin(pin);
  }

  @override
  Future<String?> getStealthPin() {
    return _datasource.getStealthPin();
  }

  @override
  Future<bool> arePinsExist() {
    return _datasource.arePinsExist();
  }

  @override
  Future<MyError?> deleteOriginalPin() {
    return _datasource.deleteOriginalPin();
  }

  @override
  Future<MyError?> deleteStealthPin() {
    return _datasource.deleteStealthPin();
  }
}
