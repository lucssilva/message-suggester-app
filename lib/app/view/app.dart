import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:message_suggester_app/l10n/l10n.dart';
import 'package:message_suggester_app/suggestions/suggestions.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) => ShadApp.custom(
    appBuilder: (context) => const MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: _AppHome(),
    ),
  );
}

class _AppHome extends StatelessWidget {
  const _AppHome();

  @override
  Widget build(BuildContext context) => SuggestionsPage(
    apiClient: SuggestionsApiClient(
      httpClient: http.Client(),
      baseUrl: const String.fromEnvironment(
        'API_BASE_URL',
        defaultValue: 'https://api.example.com',
      ),
    ),
  );
}
