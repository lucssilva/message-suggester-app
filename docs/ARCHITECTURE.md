# AI Message Suggester — Architecture

**Stack:** Flutter 3.38+, `flutter_bloc`, `http`, `shadcn_ui`, `flutter_gemma`.

---

## 1. Data Flow & Layers

```mermaid
graph TD
    View[Presentation: suggestions/view] -->|events| Cubit[State: suggestions/bloc]
    Cubit -->|HTTP| Data[Data: suggestions/data]
    Cubit -->|Local AI| Gemma[On-Device: suggestions/gemma]
    Data -->|response| Cubit
    Cubit -->|state| View
```

| Layer | Responsibility |
|-------|----------------|
| **Presentation** | `ShadView` widgets. Pure UI, no logic. |
| **State** | `SuggestionsCubit`. Maps result/errors to UI states. |
| **Data** | `SuggestionsApiClient`. Handles HTTP parsing & typed exceptions. |
| **On-Device AI** | `GemmaService`. Autocomplete & Guardrails. |

## 2. Development Standards

### 2.1 Code & State
- **Style**: `very_good_analysis`. Use expression functions; omit types on overrides.
- **State Mgmt**: `Cubit` for async data; `EmitterNotifier` for ephemeral UI events.
- **Micro-Commits**: **Mandatory.** Documentation and code must be committed in logical steps.

### 2.2 UI Architecture (Ecological Atomic Design)
Build bottom-up: **Tokens** (Colors/Spacings) → **Atoms** (`ShadButton`) → **Molecules** (`SuggestionCard`) → **Organisms** (Input Form) → **Pages**.

### 2.3 Error & Status Mapping
| Status | Exception | User Message |
|--------|-----------|--------------|
| 400 | `ValidationExc` | Check inputs and try again. |
| 429 | `RateLimitExc` | Too many requests. Wait [X]s. |
| 5xx | `Server/ServiceExc` | Service unavailable. Fallback applied. |
| Net | `NetworkExc` | No connection. |

### 2.4 Testing Strategy
- **Unit**: All Cubit state transitions and API client parsing logic (Mocked HTTP).
- **Widget**: Main screen rendering, loading states, and error banner visibility.
- **Integration**: Critical flows (Birthday + Friend) via Patrol.

## 3. Key Decisions (ADRs)

- [ADR-002](adr/ADR-002-state-management-emitter-notifier.md): Cubit for states, EmitterNotifier for events.
- [ADR-004](adr/ADR-004-http-client-http-over-dio.md): `http` over `dio` for simplicity.
- [ADR-005](adr/ADR-005-on-device-llm-flutter-gemma.md): `flutter_gemma` for guardrails/autocomplete.
- [ADR-006](adr/ADR-006-ui-components-shadcn-flutter.md): `shadcn_ui` for premium aesthetics.
