# AI Message Suggester — Implementation Plan (Micro-Commits)

> **Strategy:** Each numbered step is a single micro-commit. Feature commits are followed by a test commit. Integration tests with Patrol are added at logical milestones when enough features are wired together.

> **Scope:** Core API + UI only. On-device AI (`flutter_gemma`) and splash screen (model download) are deferred to a future iteration.

---

## Current State

The project is a VGV Flutter template with:
- Counter feature (to be removed)
- `flutter_bloc`, `very_good_analysis`, `bloc_test`, `mocktail` already configured
- Flavors: `development`, `staging`, `production`
- l10n with `en` and `es` (needs `pt_BR` per PRD)
- Test helpers with `pumpApp` extension

## Target State

AI Message Suggester with:
- `http` for API calls → `SuggestionsApiClient`
- `shadcn_ui` for UI → `ShadApp.custom` + `ShadCard`, `ShadButton`, `ShadSelect`, `ShadInput`, `ShadIconButton`
- `SuggestionsCubit` (plain Cubit, no EmitterNotifier needed per docs)
- Ecological Atomic Design UI hierarchy
- Patrol integration tests for critical flows

---

## Architecture Overview

```mermaid
graph TD
    subgraph Presentation
        XP[XPage: SuggestionsPage]
        W[Widget: SuggestionForm]
        C[Component: SuggestionCard]
        BE[BaseElement: AppButton, AppSelect]
        AT[AtomicToken: app_icons, formatters]
    end
    subgraph State
        Cubit[SuggestionsCubit]
    end
    subgraph Data
        ApiClient[SuggestionsApiClient - http]
    end

    XP --> W
    W --> C
    W --> BE
    BE --> AT
    C --> BE
    XP -->|BlocProvider| Cubit
    Cubit -->|fetchSuggestions| ApiClient
```

---

## Phase 1 — Project Scaffolding

### Commit 1: Remove counter feature and clean up

**What:** Delete `lib/counter/` directory and all counter-related tests. Remove counter imports from [`app.dart`](lib/app/view/app.dart) and [`app_test.dart`](test/app/view/app_test.dart).

**Files changed:**
- Delete `lib/counter/` (entire directory)
- Delete `test/counter/` (entire directory)
- Update `lib/app/view/app.dart` — remove counter import, set `home` to a placeholder `Scaffold`
- Update `test/app/view/app_test.dart` — remove counter references

### Commit 2: Add dependencies to pubspec.yaml

**What:** Add `http`, `shadcn_ui` to dependencies. Add `patrol` to dev_dependencies. Run `flutter pub get`.

**Files changed:**
- [`pubspec.yaml`](pubspec.yaml) — add:
  ```yaml
  dependencies:
    http: ^1.4.0
    shadcn_ui: ^0.0.31
    # existing: bloc, flutter, flutter_bloc, flutter_localizations, intl

  dev_dependencies:
    patrol: ^3.x.x
    # existing: bloc_lint, bloc_test, bloc_tools, flutter_test, mocktail, very_good_analysis
  ```

### Commit 3: Create suggestions feature folder structure (empty barrel files)

**What:** Create the feature folder structure with empty barrel exports.

**Files created:**
```
lib/
  suggestions/
    suggestions.dart              (barrel)
    data/
      suggestions_api_client.dart
      suggestion_request.dart
      suggestion_response.dart
      exceptions.dart
    bloc/
      suggestions_cubit.dart
      suggestions_state.dart
    view/
      suggestions_page.dart
    tokens/
      app_icons.dart
      app_typography.dart
    elements/
      app_button.dart
      app_select.dart
      app_input.dart
      app_loader.dart
    components/
      suggestion_card.dart
      occasion_select.dart
      relationship_select.dart
      error_banner.dart
    widgets/
      suggestion_form.dart
      suggestion_list.dart
```

> Note: Test files go in `test/suggestions/` mirroring the lib structure.

---

## Phase 2 — Data Layer (Models + API Client)

### Commit 4: Define domain models and exceptions

**What:** Create typed exceptions and request/response models.

**Files created:**
- `lib/suggestions/data/suggestion_request.dart` — `SuggestionRequest` with `occasion` and `relationship`
- `lib/suggestions/data/suggestion_response.dart` — `SuggestionResponse` with `List<String> suggestions`
- `lib/suggestions/data/exceptions.dart` — `ValidationException`, `RateLimitException`, `ServerException`, `NetworkException`

### Commit 5: Unit test — domain models and exceptions

**What:** Test model serialization/deserialization and exception properties.

**Files created:**
- `test/suggestions/data/suggestion_request_test.dart`
- `test/suggestions/data/suggestion_response_test.dart`
- `test/suggestions/data/exceptions_test.dart`

### Commit 6: Implement `SuggestionsApiClient`

**What:** HTTP client with `fetchSuggestions` method. Takes `http.Client` via constructor injection. Parses responses and throws typed exceptions based on status codes (400, 429, 503, network).

**Files created:**
- `lib/suggestions/data/suggestions_api_client.dart`

**Key logic:**
```dart
class SuggestionsApiClient {
  SuggestionsApiClient({required http.Client httpClient, required String baseUrl})
  Future<SuggestionResponse> fetchSuggestions(SuggestionRequest request)
  // POST /v1/suggestions
  // Switch on statusCode → 200: parse, 400: ValidationException, 429: RateLimitException, 503: ServerException
  // Catch SocketException → NetworkException
}
```

### Commit 7: Unit test — `SuggestionsApiClient`

**What:** Mock `http.Client` and test all status code paths and network error.

**Files created:**
- `test/suggestions/data/suggestions_api_client_test.dart`

**Test cases:**
- 200 → returns `SuggestionResponse`
- 400 → throws `ValidationException`
- 429 → throws `RateLimitException` with `retryAfter`
- 503 → throws `ServerException`
- Network error → throws `NetworkException`
- Malformed JSON → throws `FormatException`

---

## Phase 3 — State Layer (Cubit)

### Commit 8: Define `SuggestionsState` sealed class

**What:** Create the state model for the Cubit.

**Files created:**
- `lib/suggestions/bloc/suggestions_state.dart`

```dart
sealed class SuggestionsState {}
class SuggestionsInitial extends SuggestionsState {}
class SuggestionsLoadInProgress extends SuggestionsState {}
class SuggestionsLoadSuccess extends SuggestionsState {
  final List<String> suggestions;
}
class SuggestionsLoadFailure extends SuggestionsState {
  final String message;
}
```

### Commit 9: Implement `SuggestionsCubit`

**What:** Cubit with `fetchSuggestions` method. Inject `SuggestionsApiClient`. Emits loading → success/failure. Maps exceptions to user-friendly messages per architecture error table.

**Files created:**
- `lib/suggestions/bloc/suggestions_cubit.dart`

**Error mapping:**
| Exception | User Message |
|-----------|-------------|
| `ValidationException` | "Check inputs and try again." |
| `RateLimitException` | "Too many requests. Wait {retryAfter}s." |
| `ServerException` | "Service unavailable." |
| `NetworkException` | "No connection." |

### Commit 10: Unit test — `SuggestionsCubit`

**What:** Use `blocTest` to verify all state transitions. Mock `SuggestionsApiClient`.

**Files created:**
- `test/suggestions/bloc/suggestions_cubit_test.dart`

**Test cases:**
- Initial state is `SuggestionsInitial`
- `fetchSuggestions` emits `[loading, success]` on success
- `fetchSuggestions` emits `[loading, failure]` on `ValidationException`
- `fetchSuggestions` emits `[loading, failure]` on `RateLimitException`
- `fetchSuggestions` emits `[loading, failure]` on `ServerException`
- `fetchSuggestions` emits `[loading, failure]` on `NetworkException`

---

## Phase 4 — UI Tokens & Base Elements (Ecological Atomic Design)

### Commit 11: Create atomic tokens — icons and typography

**What:** Define `AppIcons` (wrapping `LucideIcons`) and `AppTypography` tokens.

**Files created:**
- `lib/suggestions/tokens/app_icons.dart` — `AppIcons` abstract class with static `IconData` getters
- `lib/suggestions/tokens/app_typography.dart` — Text style constants

### Commit 12: Create base elements — `AppButton`, `AppLoader`

**What:** Reusable shadcn-based button and loader widgets.

**Files created:**
- `lib/suggestions/elements/app_button.dart` — wraps `ShadButton` with project styling
- `lib/suggestions/elements/app_loader.dart` — wraps `ShadProgress` or `CircularProgressIndicator`

### Commit 13: Widget test — `AppButton`, `AppLoader`

**What:** Test rendering and tap callbacks.

**Files created:**
- `test/suggestions/elements/app_button_test.dart`
- `test/suggestions/elements/app_loader_test.dart`

### Commit 14: Create base elements — `AppSelect`, `AppInput`

**What:** Reusable shadcn-based select dropdown and text input widgets.

**Files created:**
- `lib/suggestions/elements/app_select.dart` — wraps `ShadSelect` with project theming
- `lib/suggestions/elements/app_input.dart` — wraps `ShadInput` with max-length and validation

### Commit 15: Widget test — `AppSelect`, `AppInput`

**What:** Test rendering, selection callbacks, input validation.

**Files created:**
- `test/suggestions/elements/app_select_test.dart`
- `test/suggestions/elements/app_input_test.dart`

---

## Phase 5 — UI Components

### Commit 16: Create `SuggestionCard` component

**What:** `ShadCard` displaying a suggestion text with Copy and Share `ShadIconButton` actions.

**Files created:**
- `lib/suggestions/components/suggestion_card.dart`

**Features:**
- Displays suggestion text
- Copy button → copies to clipboard via `Clipboard.setData`
- Share button → invokes `Share.share` from `share_plus` (add dependency if needed)

### Commit 17: Widget test — `SuggestionCard`

**What:** Test card renders text, copy/share buttons are present.

**Files created:**
- `test/suggestions/components/suggestion_card_test.dart`

### Commit 18: Create `OccasionSelect` and `RelationshipSelect` components

**What:** Preset dropdowns using `AppSelect` with predefined options plus "Other" free-text.

**Files created:**
- `lib/suggestions/components/occasion_select.dart`
- `lib/suggestions/components/relationship_select.dart`

**Presets (from PRD):**
- Occasions: Birthday, Anniversary, Wedding, Graduation, Thank You, Other
- Relationships: Friend, Family, Partner, Colleague, Other

### Commit 19: Widget test — `OccasionSelect` and `RelationshipSelect`

**What:** Test preset selection and "Other" free-text mode.

**Files created:**
- `test/suggestions/components/occasion_select_test.dart`
- `test/suggestions/components/relationship_select_test.dart`

---

## Phase 6 — UI Widgets (Composite)

### Commit 20: Create `SuggestionList` widget

**What:** Renders a `ListView` of `SuggestionCard` widgets from a list of strings.

**Files created:**
- `lib/suggestions/widgets/suggestion_list.dart`

### Commit 21: Widget test — `SuggestionList`

**What:** Test that N suggestions render N cards.

**Files created:**
- `test/suggestions/widgets/suggestion_list_test.dart`

### Commit 22: Create `SuggestionForm` widget

**What:** Composes `OccasionSelect`, `RelationshipSelect`, and `AppButton` (Get Suggestions). Handles form validation and calls cubit.

**Files created:**
- `lib/suggestions/widgets/suggestion_form.dart`

### Commit 23: Widget test — `SuggestionForm`

**What:** Test form renders both selects and button, validates empty state, calls fetchSuggestions.

**Files created:**
- `test/suggestions/widgets/suggestion_form_test.dart`

---

## Phase 7 — Page & App Integration

### Commit 24: Create `SuggestionsPage` (X-Page)

**What:** Final page composing `SuggestionForm` + state-driven rendering (loading, success with `SuggestionList`, error banner). Wraps with `BlocProvider<SuggestionsCubit>`.

**Files created:**
- `lib/suggestions/view/suggestions_page.dart`

**State rendering:**
```dart
switch (state) {
  SuggestionsInitial() => SuggestionForm(),
  SuggestionsLoadInProgress() => Column([SuggestionForm(disabled), AppLoader()]),
  SuggestionsLoadSuccess() => Column([SuggestionForm(), SuggestionList(suggestions)]),
  SuggestionsLoadFailure() => Column([SuggestionForm(), ErrorBanner(message)]),
}
```

### Commit 25: Widget test — `SuggestionsPage`

**What:** Test full page rendering for all states using mocked cubit.

**Files created:**
- `test/suggestions/view/suggestions_page_test.dart`

**Test cases:**
- Renders form in initial state
- Shows loader during loading
- Shows suggestion cards on success
- Shows error message on failure

### Commit 26: Wire up `ShadApp.custom` in `App` and update `bootstrap.dart`

**What:** Replace `MaterialApp` with `ShadApp.custom` wrapping `MaterialApp`. Wire `SuggestionsApiClient` with base URL from flavor env. Set `SuggestionsPage` as home.

**Files changed:**
- [`lib/app/view/app.dart`](lib/app/view/app.dart) — `ShadApp.custom` + `MaterialApp`
- [`lib/bootstrap.dart`](lib/bootstrap.dart) — inject `SuggestionsApiClient` and `SuggestionsCubit`
- [`lib/main_development.dart`](lib/main_development.dart) — pass development base URL
- [`lib/main_staging.dart`](lib/main_staging.dart) — pass staging base URL
- [`lib/main_production.dart`](lib/main_production.dart) — pass production base URL

### Commit 27: Widget test — `App` with `ShadApp.custom`

**What:** Update existing app test to verify `SuggestionsPage` renders.

**Files changed:**
- [`test/app/view/app_test.dart`](test/app/view/app_test.dart) — verify `SuggestionsPage` renders

---

## Phase 8 — Localization

### Commit 28: Add `pt_BR` locale and update l10n strings

**What:** Add `app_pt.arb`, update `app_en.arb` with all suggestion-related strings.

**Files changed/created:**
- [`lib/l10n/arb/app_en.arb`](lib/l10n/arb/app_en.arb) — add: `suggestionsTitle`, `getSuggestions`, `occasionLabel`, `relationshipLabel`, `occasionBirthday`, etc.
- Create `lib/l10n/arb/app_pt.arb` — Portuguese translations
- Update `lib/l10n/arb/app_es.arb` if needed

### Commit 29: Widget test — l10n rendering

**What:** Verify key strings render in both locales.

**Files created:**
- `test/suggestions/view/suggestions_page_l10n_test.dart`

---

## Phase 9 — Patrol Integration Tests

### Commit 30: Set up Patrol configuration

**What:** Add Patrol native automation setup for Android/iOS. Create Patrol test configuration.

**Files created:**
- `integration_test/` directory
- `integration_test/setup.dart` — Patrol test configuration

### Commit 31: Integration test — Happy path (Birthday + Friend)

**What:** IT-001: Full flow from launch → select Birthday → select Friend → tap Get Suggestions → verify suggestion cards rendered.

**Files created:**
- `integration_test/suggestions_happy_path_test.dart`

### Commit 32: Integration test — Loading state visible

**What:** IT-002: Verify loading indicator appears while API call is in-flight.

**Files created:**
- `integration_test/suggestions_loading_state_test.dart`

### Commit 33: Integration test — Error states (400, 429)

**What:** IT-003/IT-004: Verify validation error and rate-limit error messages display correctly.

**Files created:**
- `integration_test/suggestions_error_states_test.dart`

---

## Phase 10 — Polish & Final Cleanup

### Commit 34: Add error banner component

**What:** Create a reusable error banner widget for displaying user-friendly error messages.

**Files created:**
- `lib/suggestions/components/error_banner.dart`

### Commit 35: Widget test — error banner

**What:** Test error banner renders message and has dismiss action.

**Files created:**
- `test/suggestions/components/error_banner_test.dart`

### Commit 36: Final barrel exports and cleanup

**What:** Update all barrel files, remove unused imports, verify `flutter analyze` passes, verify all tests pass.

**Files changed:**
- `lib/suggestions/suggestions.dart` — export all public APIs
- Any files with lint issues

### Commit 37: Update `test/helpers/pump_app.dart` for `ShadApp`

**What:** Update test helper to wrap widgets in `ShadApp.custom` + `MaterialApp` for proper shadcn component rendering in tests.

**Files changed:**
- [`test/helpers/pump_app.dart`](test/helpers/pump_app.dart)

---

## Commit Summary Table

| # | Type | Commit Message | Tests Included |
|---|------|---------------|----------------|
| 1 | chore | Remove counter feature and clean up | — |
| 2 | chore | Add http, shadcn_ui, patrol dependencies | — |
| 3 | chore | Create suggestions feature folder structure | — |
| 4 | feat | Define domain models and typed exceptions | — |
| 5 | test | Unit tests for models and exceptions | ✅ Models, Exceptions |
| 6 | feat | Implement SuggestionsApiClient with http | — |
| 7 | test | Unit tests for SuggestionsApiClient | ✅ API client |
| 8 | feat | Define SuggestionsState sealed class | — |
| 9 | feat | Implement SuggestionsCubit | — |
| 10 | test | Unit tests for SuggestionsCubit | ✅ Cubit states |
| 11 | feat | Create atomic tokens - icons and typography | — |
| 12 | feat | Create base elements - AppButton, AppLoader | — |
| 13 | test | Widget tests for AppButton, AppLoader | ✅ Button, Loader |
| 14 | feat | Create base elements - AppSelect, AppInput | — |
| 15 | test | Widget tests for AppSelect, AppInput | ✅ Select, Input |
| 16 | feat | Create SuggestionCard component | — |
| 17 | test | Widget test for SuggestionCard | ✅ Card |
| 18 | feat | Create OccasionSelect and RelationshipSelect | — |
| 19 | test | Widget tests for select components | ✅ Selects |
| 20 | feat | Create SuggestionList widget | — |
| 21 | test | Widget test for SuggestionList | ✅ List |
| 22 | feat | Create SuggestionForm widget | — |
| 23 | test | Widget test for SuggestionForm | ✅ Form |
| 24 | feat | Create SuggestionsPage X-Page | — |
| 25 | test | Widget test for SuggestionsPage | ✅ Page states |
| 26 | feat | Wire ShadApp.custom and bootstrap with DI | — |
| 27 | test | Widget test for App with ShadApp | ✅ App |
| 28 | feat | Add pt_BR locale and l10n strings | — |
| 29 | test | Widget test for l10n rendering | ✅ Localization |
| 30 | chore | Set up Patrol configuration | — |
| 31 | test(integration) | Patrol: Happy path Birthday + Friend | ✅ IT-001 |
| 32 | test(integration) | Patrol: Loading state visible | ✅ IT-002 |
| 33 | test(integration) | Patrol: Error states 400 and 429 | ✅ IT-003, IT-004 |
| 34 | feat | Add error banner component | — |
| 35 | test | Widget test for error banner | ✅ Error banner |
| 36 | chore | Final barrel exports and cleanup | — |
| 37 | chore | Update test helpers for ShadApp | — |

---

## Dependency Flow

```mermaid
graph LR
    subgraph Phase 1 - Scaffolding
        C1[1: Remove counter]
        C2[2: Add deps]
        C3[3: Folder structure]
    end

    subgraph Phase 2 - Data Layer
        C4[4: Models]
        C5[5: Test models]
        C6[6: ApiClient]
        C7[7: Test ApiClient]
    end

    subgraph Phase 3 - State
        C8[8: State class]
        C9[9: Cubit]
        C10[10: Test Cubit]
    end

    subgraph Phase 4 - Tokens and Elements
        C11[11: Tokens]
        C12[12: Button+Loader]
        C13[13: Test Button+Loader]
        C14[14: Select+Input]
        C15[15: Test Select+Input]
    end

    subgraph Phase 5 - Components
        C16[16: SuggestionCard]
        C17[17: Test Card]
        C18[18: Selects]
        C19[19: Test Selects]
    end

    subgraph Phase 6 - Widgets
        C20[20: SuggestionList]
        C21[21: Test List]
        C22[22: SuggestionForm]
        C23[23: Test Form]
    end

    subgraph Phase 7 - Page and App
        C24[24: SuggestionsPage]
        C25[25: Test Page]
        C26[26: ShadApp wiring]
        C27[27: Test App]
    end

    subgraph Phase 8 - L10n
        C28[28: pt_BR strings]
        C29[29: Test l10n]
    end

    subgraph Phase 9 - Integration
        C30[30: Patrol setup]
        C31[31: IT happy path]
        C32[32: IT loading]
        C33[33: IT errors]
    end

    subgraph Phase 10 - Polish
        C34[34: Error banner]
        C35[35: Test banner]
        C36[36: Cleanup]
        C37[37: Update helpers]
    end

    C1 --> C2 --> C3
    C3 --> C4 --> C5 --> C6 --> C7
    C7 --> C8 --> C9 --> C10
    C3 --> C11 --> C12 --> C13 --> C14 --> C15
    C15 --> C16 --> C17 --> C18 --> C19
    C19 --> C20 --> C21 --> C22 --> C23
    C10 --> C24
    C23 --> C24
    C24 --> C25 --> C26 --> C27
    C27 --> C28 --> C29
    C29 --> C30 --> C31 --> C32 --> C33
    C27 --> C34 --> C35 --> C36 --> C37
```

---

## Notes

- **EmitterNotifier:** Not used for `SuggestionsCubit` (no ephemeral side effects per [emitter_notifier_pattern.md](docs/rules/emitter_notifier_pattern.md)). Plain Cubit is sufficient.
- **`share_plus`:** May need to be added to `pubspec.yaml` for the Share action on `SuggestionCard`. Evaluate in Commit 16.
- **Flavor base URLs:** Development/Staging/Production URLs should be configured via `--dart-define` or flavor-specific `env.dart` files.
- **Deferred to future iteration:** On-device AI (`flutter_gemma`) for autocomplete + guardrails, splash screen with model download progress.
