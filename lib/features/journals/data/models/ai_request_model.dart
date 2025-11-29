import 'package:dartz/dartz.dart';

import '../../../../core/errors/error.dart';
import '../../domain/entities/ai_request_entity.dart';

class MyAiMsgRequestModel {
  final String? text, voiceUrl, voicePath;
  final List<String> customRedFlags, customGreenFlags;

  const MyAiMsgRequestModel({
    this.text,
    this.voiceUrl,
    this.voicePath,
    this.customRedFlags = const [],
    this.customGreenFlags = const [],
  });

  static Either<MyError, MyAiMsgRequestModel> fromJson(
    Map<String, dynamic> json,
  ) {
    MyError? error;
    late String? text, voiceUrl, voicePath;
    late List<String> customRedFlags, customGreenFlags;

    _parseNullableString(json, 'text').fold((e) => error = e, (v) => text = v);
    if (error != null) return Left(error!);

    _parseNullableString(
      json,
      'voice_url',
    ).fold((e) => error = e, (v) => voiceUrl = v);
    if (error != null) return Left(error!);

    _parseNullableString(
      json,
      'voice_path',
    ).fold((e) => error = e, (v) => voicePath = v);
    if (error != null) return Left(error!);

    _parseStringList(
      json,
      'custom_red_flags',
    ).fold((e) => error = e, (v) => customRedFlags = v);
    if (error != null) return Left(error!);

    _parseStringList(
      json,
      'custom_green_flags',
    ).fold((e) => error = e, (v) => customGreenFlags = v);
    if (error != null) return Left(error!);

    return Right(
      MyAiMsgRequestModel(
        text: text,
        voiceUrl: voiceUrl,
        voicePath: voicePath,
        customRedFlags: customRedFlags,
        customGreenFlags: customGreenFlags,
      ),
    );
  }

  static MyAiMsgRequestModel fromEntity(MyAiMsgRequestEntity e) =>
      MyAiMsgRequestModel(
        text: e.text,
        voiceUrl: e.voiceUrl,
        voicePath: e.voicePath,
        customRedFlags: e.customRedFlags,
        customGreenFlags: e.customGreenFlags,
      );

  Map<String, dynamic> toJson() => {
    'text': text,
    'voice_url': voiceUrl,
    'voice_path': voicePath,
    'custom_red_flags': customRedFlags,
    'custom_green_flags': customGreenFlags,
  };

  MyAiMsgRequestEntity toEntity() => MyAiMsgRequestEntity(
    text: text,
    voiceUrl: voiceUrl,
    voicePath: voicePath,
    customRedFlags: customRedFlags,
    customGreenFlags: customGreenFlags,
  );

  //Helpers
  static Either<MyError, String?> _parseNullableString(
    Map<String, dynamic> json,
    String key,
  ) {
    final value = json[key];
    if (value == null) return Right(null);
    if (value is! String) {
      return Left(MyError('$key: Invalid type, expected String'));
    }
    return Right(value);
  }

  static Either<MyError, List<String>> _parseStringList(
    Map<String, dynamic> json,
    String key,
  ) {
    final value = json[key];
    if (value == null) return Right(const []);
    if (value is! List) {
      return Left(MyError('$key: Invalid type, expected List'));
    }
    return Right(value.cast<String>());
  }

  static MyAiMsgRequestModel empty() => MyAiMsgRequestModel(
    text: null,
    voiceUrl: null,
    voicePath: null,
    customRedFlags: [],
    customGreenFlags: [],
  );
}
