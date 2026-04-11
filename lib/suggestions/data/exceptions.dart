/// Base exception for suggestions API errors.
sealed class SuggestionsException implements Exception {
  const SuggestionsException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// 400 — Validation error (missing inputs).
class ValidationException extends SuggestionsException {
  const ValidationException([super.message = 'Check inputs and try again.']);
}

/// 429 — Rate limit exceeded.
class RateLimitException extends SuggestionsException {
  RateLimitException({required this.retryAfter, String? message})
      : super(message ?? 'Too many requests. Wait $retryAfter s.');

  final int retryAfter;
}

/// 5xx — Server / service unavailable.
class ServerException extends SuggestionsException {
  const ServerException([super.message = 'Service unavailable.']);
}

/// Network connectivity error.
class NetworkException extends SuggestionsException {
  const NetworkException([super.message = 'No connection.']);
}
