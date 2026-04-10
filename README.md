# Message Suggester App

![coverage][coverage_badge]
[![style: very good analysis][very_good_analysis_badge]][very_good_analysis_link]

AI-powered gift card message suggester. Users pick occasion + relationship to receive 2–3 personalized suggestions via a Node.js LLM API.

## Documentation Index

| Doc | Purpose |
|-----|---------|
| [**PRD.md**](docs/PRD.md) | **What** to build — requirements, API contract, acceptance criteria. |
| [**ARCHITECTURE.md**](docs/ARCHITECTURE.md) | **How** to build — layers, dev standards (micro-commits), error mapping. |
| [**ADRs**](docs/adr/README.md) | **Why** decisions were made — rationale and consequences. |

---

## Getting Started 🚀

### 1. Flutter App
Supported flavors: `development`, `staging`, `production`.

```sh
# Run Development
$ flutter run --flavor development --target lib/main_development.dart
```

### 2. Backend
Calls the [Message Suggester API](https://github.com/lucssilva/message_suggester_api).
- **Local Development**: Run `firebase emulators:start` in the backend repo.
- **Config**: Base URL is injected per flavor in `lib/main_<flavor>.dart`.

### 3. Tests 🧪
```sh
# Run all unit/widget tests
$ very_good test --coverage
```

---

## Rationale & Trade-offs (Summary)

| Area | Decision | rationale |
|------|----------|-----------|
| **Resilience** | HTTP 503 Fallback | Backend handles LLM timeouts; frontend displays a friendly fallback. |
| **Aesthetics** | shadcn_ui | Modern, premium design system with dark mode support. |
| **On-Device AI** | flutter_gemma | Autocomplete chips and input guardrails (no API cost/latency). |
| **State** | Bloc/Cubit | Unidirectional data flow; easy to test and scale. |

---

## AI Collaboration
GitHub Copilot + Antigravity (Gemini) guided the architecture and PRD optimization. Rationale and logic (e.g., error taxonomy, EmitterNotifier vs Cubit) were decided independently to ensure test compliance.

[coverage_badge]: coverage_badge.svg
[very_good_analysis_badge]: https://img.shields.io/badge/style-very_good_analysis-B22C89.svg
[very_good_analysis_link]: https://pub.dev/packages/very_good_analysis
