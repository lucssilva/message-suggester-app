# ADR-002: State Management — EmitterNotifier Pattern

**Status:** Accepted
**Date:** 2026-04-10
**Deciders:** Mobile Team

---

## Context

Flutter/Dart state management has many options. This project needs a solution that:
- Handles persistent UI state (loading, data, error).
- Handles ephemeral side effects (navigation, snackbars, dialogs) without re-triggering on UI rebuilds.
- Stays testable with minimal boilerplate.

The core problem with modeling everything as state (e.g. `state.showError = true`) is **unwanted replay**: screen rebuilds (rotation, hot reload, back navigation) persist the flag and re-trigger the action. Resetting the flag manually adds complexity and race conditions.

## Decision

Use a **custom `EmitterNotifier`** abstraction built on `flutter_bloc`'s Cubit, adding a separate ephemeral event stream via `NotifierMixin` (inspired by `bloc_presentation`).

- **State** (`emit()`): persistent, replayable — drives UI rebuilds via `EmitterBuilder`.
- **Events** (`notify()`): fire-and-forget — consumed once via `NotifierListener`, never replayed.

## Alternatives Considered

| Option | Pros | Cons | Decision |
|--------|------|------|----------|
| Pure Cubit (state only) | Simple | Side effects modeled as state → unwanted replays | Rejected |
| Full BLoC (events + states) | Explicit event classes | Boilerplate for single-action features | Rejected for simple features |
| `bloc_presentation` directly | Provides event stream | External API, less control over naming | Rejected |
| **Custom EmitterNotifier** | Clean API (`notify`/`emit`), full control, consistent naming | Custom abstraction to maintain | **Accepted** |
| Riverpod | Flexible | Team unfamiliar, migration cost | Rejected |

## Consequences

- All stateful features extend `EmitterNotifier<S>` with `NotifierMixin<S, E>`.
- Side effects (navigation, snackbars) are always `notify()`, never `emit()`.
- UI uses `EmitterBuilder` for state and `NotifierListener` for events.
- For features with **no side effects** (e.g. `SuggestionsCubit`), plain Cubit is sufficient — `EmitterNotifier` is opt-in per feature, not mandatory.
- Full BLoC with explicit event classes is not used in this project — Cubit (plain or as EmitterNotifier) covers all cases.
- Implementation guide → [emitter_notifier_pattern.md](../rules/emitter_notifier_pattern.md).

## References

- [`bloc_presentation` package](https://pub.dev/packages/bloc_presentation)
- [`flutter_bloc` Cubit docs](https://bloclibrary.dev/#/coreconcepts?id=cubit)
