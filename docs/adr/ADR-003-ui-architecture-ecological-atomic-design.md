# ADR-003: UI Component Architecture — Ecological Atomic Design

**Status:** Accepted
**Date:** 2026-04-10
**Deciders:** Mobile Team

---

## Context

As the app grows, UI components need a consistent organizational model to:
- Prevent duplication of similar widgets across features.
- Make clear where a new component belongs and which existing pieces it can compose.
- Keep lower-level components reusable and free from business logic.

## Decision

Adopt **Ecological Atomic Design** — a layered UI hierarchy inspired by [Atomic Design](https://atomicdesign.bradfrost.com/) but using an ecological succession metaphor for naming. The metaphor maps more intuitively to "complexity grows as layers compose" than the chemistry metaphor of the original.

Six layers, bottom-up: **Atomic Tokens → Base Elements → Components → Widgets → Wireframes → X-Pages**.

## Alternatives Considered

| Option | Pros | Cons | Decision |
|--------|------|------|----------|
| Standard Atomic Design (atoms/molecules/organisms/templates/pages) | Industry standard, well documented | Chemistry metaphor is abstract; "organism" is ambiguous in UI context | Rejected |
| Feature-based flat structure | Simple for small apps | Components duplicated across features; no reuse convention | Rejected |
| Design system package (separate repo) | Full isolation | Overkill for single app scope | Rejected |
| **Ecological Atomic Design** | Intuitive growth metaphor, clear layer contracts, team-aligned naming | Custom convention, onboarding requires learning layer names | **Accepted** |

## Consequences

- All UI components are placed in the layer that matches their complexity and composability.
- Each layer depends only on layers below it — no upward dependencies.
- Feature-specific logic lives only in X-Pages; lower layers are stateless/dumb.
- Usage reference → [ecological_atomic_design.md](../rules/ecological_atomic_design.md).
