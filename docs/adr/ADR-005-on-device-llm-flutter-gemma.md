# ADR-005: On-Device LLM — flutter_gemma

**Status:** Accepted
**Date:** 2026-04-10
**Deciders:** Mobile Team

---

## Context

Two on-device AI features are needed:

1. **Autocomplete hints** — free-text Occasion and Relationship inputs show 3–4 contextual suggestions as the user types, without a network call.
2. **Input guardrail** — before sending to the backend, verify that inputs describe a real occasion/relationship and are free of prompt injection, code snippets, or jailbreak attempts.

Both features must run locally to avoid latency, API cost, and privacy concerns.

## Decision

Use [`flutter_gemma`](https://pub.dev/packages/flutter_gemma) to run **Gemma 3 1B IT** on-device — the best balance of quality and resource usage tested:

| Model | Size | Notes |
|-------|------|-------|
| **Gemma 3 1B IT** ✅ | ~300 MB | Chosen. Lightweight, instruction-tuned, runs on mid-range devices. |
| Gemma 3 Nano | smaller | Multimodal (vision + text) — overkill for text-only hints. Revisit if image input is added. |
| Deepseek R1 | larger | Thinking-mode quality; too heavy for always-on features. |

Models are sourced from [Hugging Face](https://huggingface.co) (license acceptance required) or Kaggle.

### Model delivery — download on first run

> **Do not bundle the model in `assets/`.** App size would grow unacceptably for an app store release.

- Model is downloaded from a CDN/server on first run and stored in the app's local storage (`getApplicationDocumentsDirectory`).
- Download progress is surfaced on the splash screen via a linear progress indicator.
- Subsequent launches load the cached file directly.

### Lifecycle (init → session → prompt → response)

```
GemmaService.init()
  → point flutter_gemma to the local model file
  → enable GPU acceleration where available
  → create a reusable session (warm-up amortized across calls)

GemmaService.autocomplete(field, partial)
  → send prompt to existing session
  → stream/await response  →  parse 3–4 suggestions

GemmaService.isSafe(occasion, relationship)
  → send guardrail prompt
  → boolean response
```

A single `GemmaService` (at `lib/suggestions/gemma/gemma_service.dart`) wraps this lifecycle and exposes the two public methods. It is initialized once in `bootstrap.dart` and injected into `SuggestionsCubit`.

## Alternatives Considered

| Option | Pros | Cons | Decision |
|--------|------|------|----------|
| **flutter_gemma + Gemma 3 1B IT** | On-device, no API cost or latency, GPU-accelerated, privacy-first | ~300 MB storage, session startup latency, device-dependent performance | **Accepted** |
| Gemma 3 Nano | Smaller, multimodal | Text-only task doesn't need vision; fewer parameters may reduce hint quality | Considered, not chosen |
| Deepseek R1 (thinking mode) | Best reasoning quality | Too heavy for interactive autocomplete on mid-range devices | Rejected |
| Cloud LLM for hints | Best quality, no storage cost | Latency + cost per keystroke; requires auth; defeats privacy goal | Rejected |
| Rule-based guardrail | Zero overhead | Brittle against creative injection phrasing | Rejected |
| TensorFlow Lite custom model | Small | Requires training data; no prompt interface | Rejected |
| Bundle model in assets | Simplest loading | App store size limits; blocks updates without a full release | Rejected |

## Consequences

- **Storage:** ~300 MB written to app storage on first run. User is informed via splash screen progress.
- **Latency:** Session creation is slow (device-dependent). Session is kept alive for the app lifetime to amortize cost. Per-query latency is acceptable for 300 ms debounced autocomplete.
- **Device limitations:** Older or low-RAM devices may run slowly. `GemmaService` catches initialization failures and falls back gracefully: autocomplete disabled, guardrail defaults to pass-through.
- **Privacy:** All inference is on-device. No user input leaves the device for AI processing.
- **GPU acceleration:** Enabled automatically where available via `flutter_gemma`'s built-in support.
- Autocomplete calls are debounced (300 ms) to avoid saturating the model between keystrokes.
- Guardrail runs before every `fetchSuggestions` call; failure emits `SuggestionsLoadFailure` — backend is never called.
- Guardrail failures show only a generic user message — no internal details exposed.
