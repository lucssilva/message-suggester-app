import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:message_suggester_app/suggestions/data/exceptions.dart';
import 'package:message_suggester_app/suggestions/data/suggestion_request.dart';
import 'package:message_suggester_app/suggestions/data/suggestions_api_client.dart';
import 'package:mocktail/mocktail.dart';

class MockHttpClient extends Mock implements http.Client {}

void main() {
  late MockHttpClient mockHttpClient;
  late SuggestionsApiClient apiClient;

  const baseUrl = 'https://api.example.com';

  setUp(() {
    mockHttpClient = MockHttpClient();
    apiClient = SuggestionsApiClient(
      httpClient: mockHttpClient,
      baseUrl: baseUrl,
    );
  });

  setUpAll(() {
    registerFallbackValue(Uri.parse('https://example.com'));
  });

  const request = SuggestionRequest(
    occasion: 'Birthday',
    relationship: 'Friend',
  );

  group('SuggestionsApiClient', () {
    test('returns SuggestionResponse on 200', () async {
      when(
        () => mockHttpClient.post(
          any(),
          headers: any(named: 'headers'),
          body: any(named: 'body'),
        ),
      ).thenAnswer(
        (_) async => http.Response(
          '{"suggestions": ["msg1", "msg2", "msg3"]}',
          200,
        ),
      );

      final response = await apiClient.fetchSuggestions(request);

      expect(response.suggestions, ['msg1', 'msg2', 'msg3']);
    });

    test('throws ValidationException on 400', () async {
      when(
        () => mockHttpClient.post(
          any(),
          headers: any(named: 'headers'),
          body: any(named: 'body'),
        ),
      ).thenAnswer((_) async => http.Response('{}', 400));

      await expectLater(
        apiClient.fetchSuggestions(request),
        throwsA(isA<ValidationException>()),
      );
    });

    test('throws RateLimitException on 429 with retryAfter', () async {
      when(
        () => mockHttpClient.post(
          any(),
          headers: any(named: 'headers'),
          body: any(named: 'body'),
        ),
      ).thenAnswer(
        (_) async => http.Response(
          '{}',
          429,
          headers: {'retry-after': '30'},
        ),
      );

      await expectLater(
        apiClient.fetchSuggestions(request),
        throwsA(
          isA<RateLimitException>().having(
            (e) => e.retryAfter,
            'retryAfter',
            30,
          ),
        ),
      );
    });

    test(
      'throws RateLimitException with default retryAfter when header missing',
      () async {
        when(
          () => mockHttpClient.post(
            any(),
            headers: any(named: 'headers'),
            body: any(named: 'body'),
          ),
        ).thenAnswer((_) async => http.Response('{}', 429));

        await expectLater(
          apiClient.fetchSuggestions(request),
          throwsA(
            isA<RateLimitException>().having(
              (e) => e.retryAfter,
              'retryAfter',
              60,
            ),
          ),
        );
      },
    );

    test('throws ServerException on 500', () async {
      when(
        () => mockHttpClient.post(
          any(),
          headers: any(named: 'headers'),
          body: any(named: 'body'),
        ),
      ).thenAnswer((_) async => http.Response('{}', 500));

      await expectLater(
        apiClient.fetchSuggestions(request),
        throwsA(isA<ServerException>()),
      );
    });

    test('throws ServerException on 503', () async {
      when(
        () => mockHttpClient.post(
          any(),
          headers: any(named: 'headers'),
          body: any(named: 'body'),
        ),
      ).thenAnswer((_) async => http.Response('{}', 503));

      await expectLater(
        apiClient.fetchSuggestions(request),
        throwsA(isA<ServerException>()),
      );
    });

    test('throws ServerException on unexpected status codes', () async {
      when(
        () => mockHttpClient.post(
          any(),
          headers: any(named: 'headers'),
          body: any(named: 'body'),
        ),
      ).thenAnswer((_) async => http.Response('{}', 401));

      await expectLater(
        apiClient.fetchSuggestions(request),
        throwsA(isA<ServerException>()),
      );
    });
  });
}
