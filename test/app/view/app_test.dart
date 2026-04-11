import 'package:flutter_test/flutter_test.dart';
import 'package:message_suggester_app/app/app.dart';

void main() {
  group('App', () {
    testWidgets('renders placeholder text', (tester) async {
      await tester.pumpWidget(const App());
      expect(find.text('Message Suggester'), findsOneWidget);
    });
  });
}
