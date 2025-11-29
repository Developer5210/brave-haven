// Entity
import '../../data/models/jnl_model.dart';
import 'ai_request_entity.dart';
import 'ai_response_entity.dart';

class MyAiMessageEntity {
  final String? userId, syncError;
  final List<double>? waveForms;
  final String messageId, interestProfileId;
  final MyAiMsgRequestEntity request;
  final MyAiMsgResponseEntity response;
  final bool isSynced;
  final DateTime lastModifiedAt;
  final MessageStatus status;

  const MyAiMessageEntity({
    this.userId,
    this.syncError,
    this.waveForms,
    required this.messageId,
    required this.interestProfileId,
    required this.request,
    required this.response,
    required this.isSynced,
    required this.lastModifiedAt,
    required this.status,
  });

  MyAiMessageEntity copyWith({
    String? userId,
    String? syncError,
    List<double>? waveForms,
    String? messageId,
    String? interestProfileId,
    MyAiMsgRequestEntity? request,
    MyAiMsgResponseEntity? response,
    bool? isSynced,
    DateTime? lastModifiedAt,
    MessageStatus? status,
  }) {
    return MyAiMessageEntity(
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
  }
}
