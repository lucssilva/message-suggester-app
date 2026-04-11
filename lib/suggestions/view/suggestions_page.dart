import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:message_suggester_app/suggestions/bloc/suggestions_cubit.dart';
import 'package:message_suggester_app/suggestions/bloc/suggestions_state.dart';
import 'package:message_suggester_app/suggestions/components/error_banner.dart';
import 'package:message_suggester_app/suggestions/data/suggestions_api_client.dart';
import 'package:message_suggester_app/suggestions/elements/app_loader.dart';
import 'package:message_suggester_app/suggestions/tokens/app_typography.dart';
import 'package:message_suggester_app/suggestions/widgets/suggestion_form.dart';
import 'package:message_suggester_app/suggestions/widgets/suggestion_list.dart';

/// X-Page for the suggestions feature.
///
/// Provides [BlocProvider] for [SuggestionsCubit] and renders
/// state-driven UI (form, loading, success, error).
class SuggestionsPage extends StatelessWidget {
  const SuggestionsPage({required this.apiClient, super.key});

  final SuggestionsApiClient apiClient;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) => SuggestionsCubit(apiClient: apiClient),
    child: const SuggestionsView(),
  );
}

/// Inner view consuming [SuggestionsCubit] state.
class SuggestionsView extends StatelessWidget {
  const SuggestionsView({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Message Suggester')),
    body: BlocBuilder<SuggestionsCubit, SuggestionsState>(
      builder: (context, state) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Get personalized gift card messages',
              style: AppTypography.headline,
            ),
            const SizedBox(height: 24),
            SuggestionForm(
              isLoading: state is SuggestionsLoadInProgress,
              onSubmit: (occasion, relationship) =>
                  context.read<SuggestionsCubit>().fetchSuggestions(
                        occasion: occasion,
                        relationship: relationship,
                      ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: _buildStateBody(state),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _buildStateBody(SuggestionsState state) => switch (state) {
    SuggestionsInitial() => const SizedBox.shrink(),
    SuggestionsLoadInProgress() => const AppLoader(),
    SuggestionsLoadSuccess(:final suggestions) =>
      SuggestionList(suggestions: suggestions),
    SuggestionsLoadFailure(:final message) => ErrorBanner(message: message),
  };
}
