/// Response model for POST /v1/suggestions.
class SuggestionResponse {
  const SuggestionResponse({required this.suggestions});

  factory SuggestionResponse.fromJson(Map<String, dynamic> json) =>
      SuggestionResponse(
        suggestions: (json['suggestions'] as List<dynamic>)
            .cast<String>(),
      );

  final List<String> suggestions;
}
