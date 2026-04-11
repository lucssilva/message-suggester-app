import 'package:flutter_test/flutter_test.dart';
import 'package:message_suggester_app/app/app.dart';

void main() {
  group('App', () {
    testWidgets('renders SuggestionsView', (tester) async {
      await tester.pumpWidget(const App());
      await tester.pumpAndSettle();
      expect(find.text('Message Suggester'), findsOneWidget);
    });
  });
}
