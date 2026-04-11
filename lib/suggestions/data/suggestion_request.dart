/// Request model for POST /v1/suggestions.
class SuggestionRequest {
  const SuggestionRequest({
    required this.occasion,
    required this.relationship,
  });

  final String occasion;
  final String relationship;

  Map<String, dynamic> toJson() => {
    'occasion': occasion,
    'relationship': relationship,
  };
}
