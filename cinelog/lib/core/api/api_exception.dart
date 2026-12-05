/// Sealed hierarchy of API errors handled exhaustively by UI screens (R6, F10).
sealed class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

final class NoConnectionException extends ApiException {
  const NoConnectionException([super.message = 'No internet connection']);
}

final class UnauthorizedException extends ApiException {
  const UnauthorizedException([super.message = 'Session expired']);
}

final class NotFoundException extends ApiException {
  const NotFoundException([super.message = 'Resource not found']);
}

final class ClientException extends ApiException {
  const ClientException(this.statusCode, super.message);

  final int statusCode;
}

final class ServerException extends ApiException {
  const ServerException(this.statusCode, super.message);

  final int statusCode;
}

final class BadResponseException extends ApiException {
  const BadResponseException(super.message, {this.resource, this.field});

  final String? resource;
  final String? field;
}
