// lib/features/security/data/datasources/pin_local_datasource_impl.dart
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../../core/errors/error.dart';
import 'pin_local_datasource.dart';

class PinLocalDatasourceImpl implements PinLocalDatasource {
  final FlutterSecureStorage _storage;

  static const String _originalPinKey = 'original_pin';
  static const String _stealthPinKey = 'stealth_pin';

  PinLocalDatasourceImpl(this._storage);

  @override
  Future<MyError?> saveOriginalPin(String pin) async {
    try {
      await _storage.write(key: _originalPinKey, value: pin);
      return null;
    } catch (e) {
      return MyError(e.toString());
    }
  }

  @override
  Future<String?> getOriginalPin() async {
    try {
      return await _storage.read(key: _originalPinKey);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<MyError?> saveStealthPin(String pin) async {
    try {
      await _storage.write(key: _stealthPinKey, value: pin);
      return null;
    } catch (e) {
      return MyError(e.toString());
    }
  }

  @override
  Future<String?> getStealthPin() async {
    try {
      return await _storage.read(key: _stealthPinKey);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<MyError?> deleteOriginalPin() async {
    try {
      await _storage.delete(key: _originalPinKey);
      return null;
    } catch (e) {
      return MyError(e.toString());
    }
  }

  @override
  Future<MyError?> deleteStealthPin() async {
    try {
      await _storage.delete(key: _stealthPinKey);
      return null;
    } catch (e) {
      return MyError(e.toString());
    }
  }

  @override
  Future<bool> arePinsExist() async {
    try {
      final originalPin = await _storage.read(key: _originalPinKey);
      final stealthPin = await _storage.read(key: _stealthPinKey);
      return originalPin != null && stealthPin != null;
    } catch (e) {
      return false;
    }
  }
}
