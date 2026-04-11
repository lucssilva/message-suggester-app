import 'package:flutter_test/flutter_test.dart';
import 'package:message_suggester_app/suggestions/data/suggestion_request.dart';

void main() {
  group('SuggestionRequest', () {
    test('toJson returns correct map', () {
      const request = SuggestionRequest(
        occasion: 'Birthday',
        relationship: 'Friend',
      );

      final json = request.toJson();

      expect(json, {
        'occasion': 'Birthday',
        'relationship': 'Friend',
      });
    });

    test('holds provided values', () {
      const request = SuggestionRequest(
        occasion: 'Anniversary',
        relationship: 'Partner',
      );

      expect(request.occasion, 'Anniversary');
      expect(request.relationship, 'Partner');
    });
  });
}
