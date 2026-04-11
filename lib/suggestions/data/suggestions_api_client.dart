import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:message_suggester_app/suggestions/data/exceptions.dart';
import 'package:message_suggester_app/suggestions/data/suggestion_request.dart';
import 'package:message_suggester_app/suggestions/data/suggestion_response.dart';

/// HTTP client for the Suggestions API.
///
/// Uses constructor-injected [http.Client] for testability.
/// Throws typed [SuggestionsException] subclasses based on status codes.
class SuggestionsApiClient {
  SuggestionsApiClient({
    required http.Client httpClient,
    required String baseUrl,
  })  : _httpClient = httpClient,
        _baseUrl = baseUrl;

  final http.Client _httpClient;
  final String _baseUrl;

  /// Fetches suggestions from POST /v1/suggestions.
  Future<SuggestionResponse> fetchSuggestions(
    SuggestionRequest request,
  ) async {
    final uri = Uri.parse('$_baseUrl/v1/suggestions');
    final response = await _httpClient.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(request.toJson()),
    );

    return switch (response.statusCode) {
      200 => SuggestionResponse.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      ),
      400 => throw const ValidationException(),
      429 => throw RateLimitException(
        retryAfter: int.tryParse(
          response.headers['retry-after'] ?? '',
        ) ??
            60,
      ),
      >= 500 => throw const ServerException(),
      _ => throw ServerException('Unexpected: ${response.statusCode}'),
    };
  }
}
