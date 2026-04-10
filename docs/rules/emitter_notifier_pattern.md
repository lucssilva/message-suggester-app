# Emitter Notifier Pattern

> **Why this pattern?** See [ADR-002](../adr/ADR-002-state-management-emitter-notifier.md).

> **Project scope:** This pattern is opt-in per feature. `SuggestionsCubit` — the only feature in this project — has no ephemeral side effects (navigation, snackbars) and uses **plain Cubit**. Apply EmitterNotifier only when `notify()` is genuinely needed.

| Concept | Role | Persistence | Widget |
|---------|------|-------------|--------|
| **State** | How the UI *is* (loading, data, error) | Persistent, replayable | `EmitterBuilder` |
| **Event** | What the UI should *do* once (navigate, snackbar) | Fire-and-forget | `NotifierListener` |

## Data Flow

```mermaid
sequenceDiagram
    participant UI
    participant EN as EmitterNotifier
    participant Repo

    UI->>EN: call method (e.g. search)
    EN->>EN: emit(Loading)
    EN->>Repo: fetch data
    Repo-->>EN: result

    alt Success
        EN->>EN: emit(Loaded)
    else Failure
        EN->>EN: emit(Error)
        EN->>UI: notify(ShowErrorEvent)
        Note right of UI: Event consumed once, not persisted
    end
```

## Implementation

### 1. Define State and Events

```dart
sealed class SearchState {}
class SearchLoading extends SearchState {}
class SearchLoaded extends SearchState {
  final List<Product> products;
  SearchLoaded(this.products);
}
class SearchError extends SearchState {
  final String message;
  SearchError(this.message);
}

sealed class SearchEvent {}
class ShowSearchError extends SearchEvent {
  final String message;
  ShowSearchError(this.message);
}
```

### 2. Create EmitterNotifier

```dart
class SearchNotifier extends EmitterNotifier<SearchState>
    with NotifierMixin<SearchState, SearchEvent> {
  SearchNotifier(this._repo) : super(SearchLoading());

  final ProductRepository _repo;

  Future<void> search(String term) async {
    emit(SearchLoading());
    try {
      final products = await _repo.searchProducts(term);
      emit(SearchLoaded(products));
    } catch (e) {
      emit(SearchError('Failed to search'));
      notify(ShowSearchError(e.toString()));
    }
  }
}
```

### 3. Consume in UI

```dart
NotifierListener<SearchNotifier, SearchEvent>(
  notifier: searchNotifier,
  listener: (context, event) {
    if (event is ShowSearchError) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(event.message)),
      );
    }
  },
  child: EmitterBuilder<SearchNotifier, SearchState>(
    emitter: searchNotifier,
    builder: (context, state) => switch (state) {
      SearchLoading() => const Center(child: CircularProgressIndicator()),
      SearchLoaded(:final products) => ListView(children: products.map(...).toList()),
      SearchError(:final message) => Center(child: Text(message)),
    },
  ),
)
```
