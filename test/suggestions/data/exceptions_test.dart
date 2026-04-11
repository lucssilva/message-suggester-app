import 'package:flutter_test/flutter_test.dart';
import 'package:message_suggester_app/suggestions/data/exceptions.dart';

void main() {
  group('ValidationException', () {
    test('has default message', () {
      const exception = ValidationException();
      expect(exception.message, 'Check inputs and try again.');
    });

    test('accepts custom message', () {
      const exception = ValidationException('Custom');
      expect(exception.message, 'Custom');
    });
  });

  group('RateLimitException', () {
    test('holds retryAfter', () {
      final exception = RateLimitException(retryAfter: 30);
      expect(exception.retryAfter, 30);
    });

    test('has default message including retryAfter', () {
      final exception = RateLimitException(retryAfter: 60);
      expect(exception.message, contains('60'));
    });
  });

  group('ServerException', () {
    test('has default message', () {
      const exception = ServerException();
      expect(exception.message, 'Service unavailable.');
    });
  });

  group('NetworkException', () {
    test('has default message', () {
      const exception = NetworkException();
      expect(exception.message, 'No connection.');
    });
  });

  group('SuggestionsException', () {
    test('subtypes are sealed', () {
      // Verify all exception types are SuggestionsException subtypes
      expect(
        const ValidationException(),
        isA<SuggestionsException>(),
      );
      expect(
        RateLimitException(retryAfter: 10),
        isA<SuggestionsException>(),
      );
      expect(
        const ServerException(),
        isA<SuggestionsException>(),
      );
      expect(
        const NetworkException(),
        isA<SuggestionsException>(),
      );
    });
  });
}
