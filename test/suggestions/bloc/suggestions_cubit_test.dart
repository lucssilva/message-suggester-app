import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:message_suggester_app/suggestions/bloc/suggestions_cubit.dart';
import 'package:message_suggester_app/suggestions/bloc/suggestions_state.dart';
import 'package:message_suggester_app/suggestions/data/exceptions.dart';
import 'package:message_suggester_app/suggestions/data/suggestion_request.dart';
import 'package:message_suggester_app/suggestions/data/suggestion_response.dart';
import 'package:message_suggester_app/suggestions/data/suggestions_api_client.dart';
import 'package:mocktail/mocktail.dart';

class MockSuggestionsApiClient extends Mock
    implements SuggestionsApiClient {}

void main() {
  group('SuggestionsCubit', () {
    late MockSuggestionsApiClient mockApiClient;

    setUp(() {
      mockApiClient = MockSuggestionsApiClient();
    });

    setUpAll(() {
      registerFallbackValue(
        const SuggestionRequest(
          occasion: '',
          relationship: '',
        ),
      );
    });

    SuggestionsCubit createCubit() =>
        SuggestionsCubit(apiClient: mockApiClient);

    test('initial state is SuggestionsInitial', () {
      expect(createCubit().state, const SuggestionsInitial());
    });

    blocTest<SuggestionsCubit, SuggestionsState>(
      'emits [loading, success] on successful fetch',
      build: createCubit,
      act: (cubit) async {
        when(() => mockApiClient.fetchSuggestions(any())).thenAnswer(
          (_) async => const SuggestionResponse(
            suggestions: ['msg1', 'msg2'],
          ),
        );
        await cubit.fetchSuggestions(
          occasion: 'Birthday',
          relationship: 'Friend',
        );
      },
      expect: () => [
        const SuggestionsLoadInProgress(),
        const SuggestionsLoadSuccess(suggestions: ['msg1', 'msg2']),
      ],
    );

    blocTest<SuggestionsCubit, SuggestionsState>(
      'emits [loading, failure] on ValidationException',
      build: createCubit,
      act: (cubit) async {
        when(() => mockApiClient.fetchSuggestions(any()))
            .thenThrow(const ValidationException());
        await cubit.fetchSuggestions(
          occasion: '',
          relationship: 'Friend',
        );
      },
      expect: () => [
        const SuggestionsLoadInProgress(),
        const SuggestionsLoadFailure(
          message: 'Check inputs and try again.',
        ),
      ],
    );

    blocTest<SuggestionsCubit, SuggestionsState>(
      'emits [loading, failure] on RateLimitException',
      build: createCubit,
      act: (cubit) async {
        when(() => mockApiClient.fetchSuggestions(any()))
            .thenThrow(RateLimitException(retryAfter: 30));
        await cubit.fetchSuggestions(
          occasion: 'Birthday',
          relationship: 'Friend',
        );
      },
      expect: () => [
        const SuggestionsLoadInProgress(),
        const SuggestionsLoadFailure(
          message: 'Too many requests. Wait 30 s.',
        ),
      ],
    );

    blocTest<SuggestionsCubit, SuggestionsState>(
      'emits [loading, failure] on ServerException',
      build: createCubit,
      act: (cubit) async {
        when(() => mockApiClient.fetchSuggestions(any()))
            .thenThrow(const ServerException());
        await cubit.fetchSuggestions(
          occasion: 'Birthday',
          relationship: 'Friend',
        );
      },
      expect: () => [
        const SuggestionsLoadInProgress(),
        const SuggestionsLoadFailure(message: 'Service unavailable.'),
      ],
    );

    blocTest<SuggestionsCubit, SuggestionsState>(
      'emits [loading, failure] on NetworkException',
      build: createCubit,
      act: (cubit) async {
        when(() => mockApiClient.fetchSuggestions(any()))
            .thenThrow(const NetworkException());
        await cubit.fetchSuggestions(
          occasion: 'Birthday',
          relationship: 'Friend',
        );
      },
      expect: () => [
        const SuggestionsLoadInProgress(),
        const SuggestionsLoadFailure(message: 'No connection.'),
      ],
    );

    blocTest<SuggestionsCubit, SuggestionsState>(
      'emits [loading, failure] on unexpected exception',
      build: createCubit,
      act: (cubit) async {
        when(() => mockApiClient.fetchSuggestions(any()))
            .thenThrow(Exception('unexpected'));
        await cubit.fetchSuggestions(
          occasion: 'Birthday',
          relationship: 'Friend',
        );
      },
      expect: () => [
        const SuggestionsLoadInProgress(),
        const SuggestionsLoadFailure(message: 'Something went wrong.'),
      ],
    );
  });
}
