// lib/features/ai_message/data/datasources/ai_msg_datasource.dart
import 'dart:typed_data';

import 'package:dartz/dartz.dart';

import '../../../../core/errors/error.dart';

abstract class AiMessageFunctionDatasource {
  Future<Either<MyError, Map<String, dynamic>>> analyzeText(
    String text,
    List<String> customRedFlags,
    List<String> customGreenFlags,
  );

  Future<Either<MyError, Map<String, dynamic>>> analyzeAudio(
    Uint8List bytes,
    List<String> customRedFlags,
    List<String> customGreenFlags,
  );
}
