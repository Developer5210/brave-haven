// lib/features/security/domain/usecases/pin_usecases.dart
import '../../../../core/errors/error.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/pin_repository.dart';

class SaveOriginalPinUseCase implements MyUseCase<MyError?, String> {
  final PinRepository _repository;

  SaveOriginalPinUseCase(this._repository);

  @override
  Future<MyError?> call({required String param}) async {
    return _repository.saveOriginalPin(param);
  }
}

class SaveStealthPinUseCase implements MyUseCase<MyError?, String> {
  final PinRepository _repository;

  SaveStealthPinUseCase(this._repository);

  @override
  Future<MyError?> call({required String param}) async {
    return _repository.saveStealthPin(param);
  }
}

class GetOriginalPinUseCase implements MyUseCase<String?, void> {
  final PinRepository _repository;

  GetOriginalPinUseCase(this._repository);

  @override
  Future<String?> call({required void param}) async {
    return _repository.getOriginalPin();
  }
}

class GetStealthPinUseCase implements MyUseCase<String?, void> {
  final PinRepository _repository;

  GetStealthPinUseCase(this._repository);

  @override
  Future<String?> call({required void param}) async {
    return _repository.getStealthPin();
  }
}

class ArePinsExistUseCase implements MyUseCase<bool, void> {
  final PinRepository _repository;

  ArePinsExistUseCase(this._repository);

  @override
  Future<bool> call({required void param}) async {
    return _repository.arePinsExist();
  }
}

class DeleteOriginalPinUseCase implements MyUseCase<MyError?, void> {
  final PinRepository _repository;

  DeleteOriginalPinUseCase(this._repository);

  @override
  Future<MyError?> call({required void param}) async {
    return _repository.deleteOriginalPin();
  }
}

class DeleteStealthPinUseCase implements MyUseCase<MyError?, void> {
  final PinRepository _repository;

  DeleteStealthPinUseCase(this._repository);

  @override
  Future<MyError?> call({required void param}) async {
    return _repository.deleteStealthPin();
  }
}

class IsOriginalPinSetUseCase implements MyUseCase<bool, void> {
  final PinRepository _repository;

  IsOriginalPinSetUseCase(this._repository);

  @override
  Future<bool> call({required void param}) async {
    final pin = await _repository.getOriginalPin();
    return pin != null && pin.isNotEmpty;
  }
}
