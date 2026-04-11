import 'package:bloc/bloc.dart';
import 'package:message_suggester_app/suggestions/data/exceptions.dart';
import 'package:message_suggester_app/suggestions/data/suggestion_request.dart';
import 'package:message_suggester_app/suggestions/data/suggestions_api_client.dart';
import 'package:message_suggester_app/suggestions/bloc/suggestions_state.dart';

/// Cubit managing suggestions state.
///
/// Maps [SuggestionsApiClient] results and errors to [SuggestionsState].
class SuggestionsCubit extends Cubit<SuggestionsState> {
  SuggestionsCubit({required SuggestionsApiClient apiClient})
      : _apiClient = apiClient,
        super(const SuggestionsInitial());

  final SuggestionsApiClient _apiClient;

  /// Fetches suggestions for the given [occasion] and [relationship].
  Future<void> fetchSuggestions({
    required String occasion,
    required String relationship,
  }) async {
    emit(const SuggestionsLoadInProgress());

    try {
      final response = await _apiClient.fetchSuggestions(
        SuggestionRequest(
          occasion: occasion,
          relationship: relationship,
        ),
      );
      emit(SuggestionsLoadSuccess(suggestions: response.suggestions));
    } on SuggestionsException catch (e) {
      emit(SuggestionsLoadFailure(message: _mapException(e)));
    } on Exception catch (_) {
      emit(const SuggestionsLoadFailure(message: 'Something went wrong.'));
    }
  }

  String _mapException(SuggestionsException e) => switch (e) {
    ValidationException() => e.message,
    RateLimitException(:final retryAfter) =>
      'Too many requests. Wait $retryAfter s.',
    ServerException() => e.message,
    NetworkException() => e.message,
  };
}
