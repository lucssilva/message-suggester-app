import 'package:message_suggester_app/app/app.dart';
import 'package:message_suggester_app/bootstrap.dart';

Future<void> main() async {
  await bootstrap(() => const App());
}
