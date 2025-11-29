// core/errors/error.dart

enum ErrorType {
  network,
  server,
  client,
  timeout,
  authentication,
  validation,
  unknown,
}

class MyError {
  final String message;
  final ErrorType type;
  final int? statusCode;
  final Map<String, dynamic>? details;

  const MyError(
    this.message, {
    this.type = ErrorType.unknown,
    this.statusCode,
    this.details,
  });

  // Factory constructors for common error types
  factory MyError.network(String message) =>
      MyError(message, type: ErrorType.network);

  factory MyError.server(String message, [int? statusCode]) =>
      MyError(message, type: ErrorType.server, statusCode: statusCode);

  factory MyError.client(String message, [int? statusCode]) =>
      MyError(message, type: ErrorType.client, statusCode: statusCode);

  factory MyError.timeout(String message) =>
      MyError(message, type: ErrorType.timeout);

  factory MyError.authentication(String message) =>
      MyError(message, type: ErrorType.authentication, statusCode: 401);

  factory MyError.validation(String message, [Map<String, dynamic>? details]) =>
      MyError(
        message,
        type: ErrorType.validation,
        statusCode: 422,
        details: details,
      );

  // // Getters for convenience
  // bool get isNetworkError => type == ErrorType.network;
  //
  // bool get isServerError => type == ErrorType.server;
  //
  // bool get isClientError => type == ErrorType.client;
  //
  // bool get isTimeoutError => type == ErrorType.timeout;
  //
  // bool get isAuthenticationError => type == ErrorType.authentication;
  //
  // bool get isValidationError => type == ErrorType.validation;
  //
  // @override
  // String toString() =>
  //     'MyError(message: $message, type: $type, statusCode: $statusCode)';
  //
  // @override
  // bool operator ==(Object other) {
  //   if (identical(this, other)) return true;
  //   return other is MyError &&
  //       other.message == message &&
  //       other.type == type &&
  //       other.statusCode == statusCode;
  // }
  //
  // @override
  // int get hashCode => message.hashCode ^ type.hashCode ^ statusCode.hashCode;
}
