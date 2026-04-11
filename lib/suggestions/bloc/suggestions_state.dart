/// State for [SuggestionsCubit].
sealed class SuggestionsState {
  const SuggestionsState();
}

/// Initial idle state.
class SuggestionsInitial extends SuggestionsState {
  const SuggestionsInitial();
}

/// Loading in progress.
class SuggestionsLoadInProgress extends SuggestionsState {
  const SuggestionsLoadInProgress();
}

/// Successfully loaded suggestions.
class SuggestionsLoadSuccess extends SuggestionsState {
  const SuggestionsLoadSuccess({required this.suggestions});

  final List<String> suggestions;
}

/// Failed to load suggestions.
class SuggestionsLoadFailure extends SuggestionsState {
  const SuggestionsLoadFailure({required this.message});

  final String message;
}
