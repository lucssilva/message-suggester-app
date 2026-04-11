import 'package:flutter_test/flutter_test.dart';
import 'package:message_suggester_app/suggestions/data/suggestion_response.dart';

void main() {
  group('SuggestionResponse', () {
    test('fromJson parses suggestions list', () {
      final json = {
        'suggestions': ['msg1', 'msg2', 'msg3'],
      };

      final response = SuggestionResponse.fromJson(json);

      expect(response.suggestions, ['msg1', 'msg2', 'msg3']);
    });

    test('fromJson handles empty suggestions', () {
      final json = {'suggestions': <String>[]};

      final response = SuggestionResponse.fromJson(json);

      expect(response.suggestions, isEmpty);
    });
  });
}
