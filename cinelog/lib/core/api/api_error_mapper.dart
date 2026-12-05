import 'dart:developer' as dev;

import 'package:cinelog/core/api/api_error_presentation.dart';
import 'package:cinelog/core/api/api_exception.dart';

/// Exhaustively maps every [ApiException] subclass to user-facing copy (R6, F10).
class ApiErrorMapper {
  const ApiErrorMapper._();

  static ApiErrorPresentation map(ApiException error) {
    return switch (error) {
      NoConnectionException() => const ApiErrorPresentation(
        title: 'You appear to be offline',
        message: 'Check your connection and tap Retry to reload.',
        isOffline: true,
      ),
      UnauthorizedException() => const ApiErrorPresentation(
        title: 'Session expired',
        message: 'Please sign in again to continue.',
        requiresLogin: true,
      ),
      NotFoundException() => const ApiErrorPresentation(
        title: 'This item is gone',
        message: 'The requested item could not be found. Go back and refresh.',
        isGone: true,
      ),
      ClientException(:final statusCode, :final message) =>
        ApiErrorPresentation(
          title: 'Request failed ($statusCode)',
          message: message,
        ),
      ServerException(:final statusCode) => ApiErrorPresentation(
        title: 'Server error ($statusCode)',
        message: 'The service is having trouble right now. Please tap Retry.',
      ),
      BadResponseException(:final resource, :final field, :final message) =>
        _logAndBuildBadResponse(resource, field, message),
    };
  }

  static ApiErrorPresentation _logAndBuildBadResponse(
    String? resource,
    String? field,
    String message,
  ) {
    dev.log(
      'BadResponse resource=${resource ?? 'unknown'} field=${field ?? 'unknown'}: $message',
      name: 'api',
    );
    return const ApiErrorPresentation(
      title: 'Unexpected data received',
      message: 'Something went wrong reading server data. Please tap Retry.',
    );
  }
}
