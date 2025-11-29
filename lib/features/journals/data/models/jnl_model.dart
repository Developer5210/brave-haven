import 'dart:convert';

import 'package:dartz/dartz.dart';

import '../../../../core/errors/error.dart';
import '../../domain/entities/jnl_entity.dart';
import 'ai_request_model.dart';
import 'ai_response_model.dart';

enum MessageStatus { sending, sent, failed }

class MyAiMessageModel {
  final String? userId, syncError;
  final List<double>? waveForms;
  final String? messageId, interestProfileId;
  final MyAiMsgRequestModel? request;
  final MyAiMsgResponseModel? response;
  final bool? isSynced;
  final DateTime? lastModifiedAt;
  final MessageStatus? status;

  const MyAiMessageModel({
    this.userId,
    this.syncError,
    this.waveForms,
    this.messageId,
    this.interestProfileId,
    this.request,
    this.response,
    this.isSynced,
    this.lastModifiedAt,
    this.status,
  });

  // ---------- copyWith ----------
  MyAiMessageModel copyWith({
    String? userId,
    String? syncError,
    List<double>? waveForms,
    String? messageId,
    String? interestProfileId,
    MyAiMsgRequestModel? request,
    MyAiMsgResponseModel? response,
    bool? isSynced,
    DateTime? lastModifiedAt,
    MessageStatus? status,
  }) => MyAiMessageModel(
    userId: userId ?? this.userId,
    syncError: syncError ?? this.syncError,
    waveForms: waveForms ?? this.waveForms,
    messageId: messageId ?? this.messageId,
    interestProfileId: interestProfileId ?? this.interestProfileId,
    request: request ?? this.request,
    response: response ?? this.response,
    isSynced: isSynced ?? this.isSynced,
    lastModifiedAt: lastModifiedAt ?? this.lastModifiedAt,
    status: status ?? this.status,
  );

  // ---------- validation (MyError?) ----------
  MyError? validate() {
    final errors = <String>[];

    if ((messageId?.isEmpty ?? true)) errors.add('Message ID is required');
    if ((interestProfileId?.isEmpty ?? true)) {
      errors.add('Interest Profile ID is required');
    }
    if ((userId?.isEmpty ?? true)) errors.add('User ID is required');
    if (request == null) errors.add('Request is required');
    if (isSynced == null) errors.add('Sync status is required');
    if (lastModifiedAt == null) errors.add('Date is required');
    if (status == null) errors.add('Status is required');

    if (errors.isNotEmpty) return MyError(errors.join('; '));
    return null;
  }

  // ---------- canonical JSON (string booleans, UTC ISO date) ----------
  Map<String, dynamic> toJson() => {
    'user_id': userId,
    'sync_error': syncError,
    'message_id': messageId,
    'interest_profile_id': interestProfileId,
    'request': request?.toJson(),
    'response': response?.toJson(),
    'is_synced': _boolToStr(isSynced),
    'wave_forms': waveForms ?? const <double>[],
    'last_modified_at': (lastModifiedAt ?? DateTime.now()).toIso8601String(),
    'status': status?.name ?? MessageStatus.sent.name,
  };

  // ---------- toEntitySafe ----------
  Either<MyError, MyAiMessageEntity> toEntitySafe() {
    final err = validate();
    if (err != null) return Left(err);

    return Right(
      MyAiMessageEntity(
        userId: userId,
        syncError: syncError,
        messageId: messageId!,
        interestProfileId: interestProfileId!,
        request: request!.toEntity(),
        response: (response ?? MyAiMsgResponseModel.empty()).toEntity(),
        isSynced: isSynced!,
        waveForms: waveForms,
        lastModifiedAt: lastModifiedAt!,
        status: status!,
      ),
    );
  }

  // ---------- fromJson ----------
  factory MyAiMessageModel.fromJson(Map<String, dynamic> json) {
    final req = _parseRequest(json['request'] ?? json['request_json']);
    final resp = _parseResponse(json['response'] ?? json['response_json']);
    final waves = _asDoubleList(json['wave_forms'] ?? json['wave_forms_json']);
    final status = _parseStatus(json['status']);

    return MyAiMessageModel(
      userId: json['user_id'] as String?,
      syncError: json['sync_error'] as String?,
      messageId: json['message_id'] as String?,
      interestProfileId: json['interest_profile_id'] as String?,
      request: req,
      response: resp,
      isSynced: _asBool(json['is_synced']),
      waveForms: waves,
      lastModifiedAt: _asDate(json['last_modified_at']),
      status: status,
    );
  }

  // ---------- fromEntity ----------
  factory MyAiMessageModel.fromEntity(MyAiMessageEntity e) => MyAiMessageModel(
    userId: e.userId,
    syncError: e.syncError,
    messageId: e.messageId,
    interestProfileId: e.interestProfileId,
    request: MyAiMsgRequestModel.fromEntity(e.request),
    response: MyAiMsgResponseModel.fromEntity(e.response),
    isSynced: e.isSynced,
    waveForms: e.waveForms,
    lastModifiedAt: e.lastModifiedAt,
    status: e.status,
  );

  // ---------- SQLite row mappers (journals table) ----------
  Map<String, Object?> toDbRow() => {
    'message_id': messageId,
    'user_id': userId,
    'interest_profile_id': interestProfileId,
    'request_json': jsonEncode(request?.toJson() ?? const <String, dynamic>{}),
    'response_json': jsonEncode(
      response?.toJson() ?? const <String, dynamic>{},
    ),
    'wave_forms_json': jsonEncode(waveForms ?? const <double>[]),
    'is_synced': _boolToStr(isSynced),
    'last_modified_at': (lastModifiedAt ?? DateTime.now()).toIso8601String(),
    'sync_error': syncError,
    'status': status?.name ?? MessageStatus.sent.name,
  };

  static MyAiMessageModel fromDbRow(Map<String, Object?> row) {
    return MyAiMessageModel.fromJson(
      {
        'message_id': row['message_id'],
        'user_id': row['user_id'],
        'interest_profile_id': row['interest_profile_id'],
        'request_json': row['request_json'],
        'response_json': row['response_json'],
        'wave_forms_json': row['wave_forms_json'],
        'is_synced': row['is_synced'],
        'last_modified_at': row['last_modified_at'],
        'sync_error': row['sync_error'],
        'status': row['status'],
      }..removeWhere((_, v) => v == null),
    );
  }

  // ---------- helpers ----------
  static String _boolToStr(bool? v) => (v ?? false) ? 'true' : 'false';

  static bool _asBool(dynamic v) {
    if (v is bool) return v;
    if (v is num) return v != 0;
    if (v is String) {
      final s = v.trim().toLowerCase();
      return s == 'true' || s == '1' || s == 'yes';
    }
    return false;
  }

  static DateTime? _asDate(dynamic v) {
    if (v == null) return null;
    if (v is DateTime) return v;
    if (v is String) return DateTime.tryParse(v);
    if (v is int) return DateTime.fromMillisecondsSinceEpoch(v, isUtc: true);
    if (v.runtimeType.toString() == 'Timestamp') {
      try {
        final ms = (v as dynamic).millisecondsSinceEpoch as int;
        return DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);
      } catch (_) {}
    }
    return null;
  }

  static List<double>? _asDoubleList(dynamic v) {
    if (v == null) return null;

    List<dynamic> raw;
    if (v is String) {
      try {
        final decoded = jsonDecode(v);
        if (decoded is List) {
          raw = decoded;
        } else {
          return const <double>[];
        }
      } catch (_) {
        return const <double>[];
      }
    } else if (v is List) {
      raw = v;
    } else {
      return const <double>[];
    }

    final out = <double>[];
    for (final e in raw) {
      if (e is num && e.isFinite) {
        out.add(e.toDouble());
      } else if (e is String) {
        final d = double.tryParse(e);
        if (d != null && d.isFinite) out.add(d);
      }
    }
    return out;
  }

  static MyAiMsgRequestModel? _parseRequest(dynamic v) {
    if (v == null) return null;
    Map<String, dynamic>? m;
    if (v is String) {
      try {
        final dec = jsonDecode(v);
        if (dec is Map) m = dec.cast<String, dynamic>();
      } catch (_) {}
    } else if (v is Map) {
      m = v.cast<String, dynamic>();
    }
    if (m == null) return null;

    return MyAiMsgRequestModel.fromJson(m).fold((_) => null, (val) => val);
  }

  static MyAiMsgResponseModel? _parseResponse(dynamic v) {
    if (v == null) return null;
    Map<String, dynamic>? m;
    if (v is String) {
      try {
        final dec = jsonDecode(v);
        if (dec is Map) m = dec.cast<String, dynamic>();
      } catch (_) {}
    } else if (v is Map) {
      m = v.cast<String, dynamic>();
    }
    if (m == null) return null;

    return MyAiMsgResponseModel.fromJson(m).fold((_) => null, (val) => val);
  }

  static MessageStatus _parseStatus(dynamic v) {
    if (v == null) return MessageStatus.sent;

    if (v is MessageStatus) return v;

    if (v is String) {
      final lower = v.toLowerCase().trim();
      switch (lower) {
        case 'sending':
          return MessageStatus.sending;
        case 'sent':
          return MessageStatus.sent;
        case 'failed':
          return MessageStatus.failed;
        default:
          return MessageStatus.sent;
      }
    }

    return MessageStatus.sent;
  }
}
