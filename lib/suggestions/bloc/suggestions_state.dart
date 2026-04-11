import 'package:equatable/equatable.dart';
import 'package:message_suggester_app/suggestions/bloc/suggestions_cubit.dart' show SuggestionsCubit;
import 'package:message_suggester_app/suggestions/suggestions.dart' show SuggestionsCubit;

/// State for [SuggestionsCubit].
sealed class SuggestionsState extends Equatable {
  const SuggestionsState();
}

/// Initial idle state.
class SuggestionsInitial extends SuggestionsState {
  const SuggestionsInitial();

  @override
  List<Object?> get props => [];
}

/// Loading in progress.
class SuggestionsLoadInProgress extends SuggestionsState {
  const SuggestionsLoadInProgress();

  @override
  List<Object?> get props => [];
}

/// Successfully loaded suggestions.
class SuggestionsLoadSuccess extends SuggestionsState {
  const SuggestionsLoadSuccess({required this.suggestions});

  final List<String> suggestions;

  @override
  List<Object?> get props => [suggestions];
}

/// Failed to load suggestions.
class SuggestionsLoadFailure extends SuggestionsState {
  const SuggestionsLoadFailure({required this.message});

  final String message;

  @override
  List<Object?> get props => [message];
}
