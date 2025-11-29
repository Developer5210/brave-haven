part of 'journal_chat_cubit.dart';

abstract class JournalChatState extends Equatable {
  const JournalChatState();

  @override
  List<Object?> get props => [];
}

class JournalChatInitial extends JournalChatState {}

class JournalChatLoading extends JournalChatState {}

class JournalChatLoaded extends JournalChatState {
  final List<MyAiMessageEntity> messages;
  final String? downloadingKey;
  final String? retryingMessageId;
  final Map<String, String> resolvedPaths;
  final String? errorMessage;

  const JournalChatLoaded({
    required this.messages,
    required this.downloadingKey,
    required this.retryingMessageId,
    this.resolvedPaths = const {},
    this.errorMessage,
  });

  JournalChatLoaded copyWith({
    List<MyAiMessageEntity>? messages,
    String? downloadingKey,
    String? retryingMessageId,
    Map<String, String>? resolvedPaths,
    String? errorMessage,
  }) {
    return JournalChatLoaded(
      messages: messages ?? this.messages,
      downloadingKey: downloadingKey ?? this.downloadingKey,
      retryingMessageId: retryingMessageId ?? this.retryingMessageId,
      resolvedPaths: resolvedPaths ?? this.resolvedPaths,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    messages,
    downloadingKey,
    retryingMessageId,
    resolvedPaths,
    errorMessage,
  ];
}

class JournalChatError extends JournalChatState {
  final String message;

  const JournalChatError(this.message);

  @override
  List<Object> get props => [message];
}
