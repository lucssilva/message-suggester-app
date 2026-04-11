import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:message_suggester_app/app/app.dart';
import 'package:message_suggester_app/suggestions/elements/app_loader.dart';
import 'package:patrol/patrol.dart';

void main() {
  patrolTest(
    'IT-002: Loading state visible while API call in-flight',
    ($) async {
      await $.pumpWidgetAndSettle(const App());

      // Select occasion
      await $(#occasionSelect).tap();
      await $('Birthday').tap();

      // Select relationship
      await $(#relationshipSelect).tap();
      await $('Friend').tap();

      // Tap Get Suggestions and immediately check for loader
      await $('Get Suggestions').tap();
      await $.pump();

      // Verify loading indicator is shown
      expect(find.byType(CircularProgressIndicator), findsWidgets);

      // Wait for the call to complete
      await $.pumpAndSettle();
    },
  );
}
