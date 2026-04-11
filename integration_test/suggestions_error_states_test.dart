import 'package:flutter_test/flutter_test.dart';
import 'package:message_suggester_app/app/app.dart';
import 'package:message_suggester_app/suggestions/components/error_banner.dart';
import 'package:patrol/patrol.dart';

void main() {
  patrolTest(
    'IT-003/004: Error states display error banner with message',
    ($) async {
      await $.pumpWidgetAndSettle(const App());

      // The app should show the form initially
      expect($('Get Suggestions'), findsOneWidget);

      // Tap Get Suggestions without selecting anything
      // (This will trigger a network call that fails since no real API)
      await $('Get Suggestions').tap();
      await $.pumpAndSettle();

      // After the failed API call, an error banner should appear
      // (Since there's no real backend, we expect a network error)
      await $.waitUntilVisible(find.byType(ErrorBanner));
      expect($(ErrorBanner), findsOneWidget);
    },
  );
}
