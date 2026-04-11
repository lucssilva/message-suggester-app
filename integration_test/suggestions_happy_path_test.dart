import 'package:flutter_test/flutter_test.dart';
import 'package:message_suggester_app/app/app.dart';
import 'package:message_suggester_app/suggestions/suggestions.dart';
import 'package:patrol/patrol.dart';

void main() {
  patrolTest(
    'IT-001: Happy path — Birthday + Friend returns suggestion cards',
    ($) async {
      await $.pumpWidgetAndSettle(const App());

      // Select occasion: Birthday
      await $(#occasionSelect).tap();
      await $('Birthday').tap();

      // Select relationship: Friend
      await $(#relationshipSelect).tap();
      await $('Friend').tap();

      // Tap Get Suggestions
      await $('Get Suggestions').tap();

      // Wait for suggestion cards to appear
      await $.waitUntilVisible(find.byType(SuggestionCard));
      expect($(SuggestionCard), findsWidgets);
    },
  );
}
