// file_upload_datasource.dart
import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:firebase_storage/firebase_storage.dart';

import '../../../../core/errors/error.dart';

abstract class FileUploadDatasource {
  Future<Either<MyError, String>> uploadFile({
    required String? localPath,
    required String storagePath,
  });
}

class FileUploadDatasourceImpl implements FileUploadDatasource {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  @override
  Future<Either<MyError, String>> uploadFile({
    required String? localPath,
    required String storagePath,
  }) async {
    try {
      if (localPath == null || localPath.isEmpty) {
        return Left(MyError('File not found: $localPath'));
      }

      final file = File(localPath);
      if (!await file.exists()) {
        return Left(MyError('File not found: $localPath'));
      }

      final ref = _storage.ref().child(storagePath);
      final task = ref.putFile(file);
      final snap = await task;
      final url = await snap.ref.getDownloadURL();
      return Right(url);
    } on FirebaseException catch (e) {
      return Left(MyError(_mapStorageError(e)));
    } catch (e) {
      return Left(MyError('File upload failed: $e'));
    }
  }

  String _mapStorageError(FirebaseException e) {
    switch (e.code) {
      case 'unauthorized':
        return 'Upload unauthorized';
      case 'canceled':
        return 'Upload canceled';
      case 'unknown':
        return 'Unknown upload error';
      case 'object-not-found':
        return 'File not found';
      case 'quota-exceeded':
        return 'Storage quota exceeded';
      case 'unauthenticated':
        return 'User not authenticated';
      default:
        return e.message ?? 'Storage error';
    }
  }
}
