# Architecture Decision Records

ADRs document significant technical decisions with context, alternatives considered, and consequences.

**Format:** `ADR-{NNN}-{short-slug}.md`
**Versioning:** `1.0` for all initial decisions. Increment minor for clarifications, major for superseding.
**Rule:** Every undocumented technical decision — package choice, pattern, architecture — must have an ADR before it is considered final. When in doubt, write one.

> ADRs are immutable once accepted. To change a decision, create a new ADR with `Supersedes: ADR-NNN` and mark the old one `Superseded`.

## Index

| ADR | Status | Decision |
|-----|--------|----------|
| [ADR-001](ADR-001-integration-testing-patrol-firebase-test-lab.md) | Accepted | Integration testing: Patrol + Firebase Test Lab |
| [ADR-002](ADR-002-state-management-emitter-notifier.md) | Accepted | State management: EmitterNotifier (Cubit + ephemeral events) |
| [ADR-003](ADR-003-ui-architecture-ecological-atomic-design.md) | Accepted | UI architecture: Ecological Atomic Design |
| [ADR-004](ADR-004-http-client-http-over-dio.md) | Accepted | HTTP client: `http` over `dio` |
| [ADR-005](ADR-005-on-device-llm-flutter-gemma.md) | Accepted | On-device LLM: `flutter_gemma` (autocomplete + guardrail) |
| [ADR-006](ADR-006-ui-components-shadcn-flutter.md) | Accepted | UI components: `shadcn_ui` community package |
