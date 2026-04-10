# ADR-006: UI Components — shadcn_ui

**Status:** Accepted
**Date:** 2026-04-10
**Deciders:** Mobile Team

---

## Context

The app needs a consistent, polished component set (cards, buttons, inputs, selects, icon buttons, toasts) that matches the mockup and supports both Material and custom theming without building from scratch.

## Decision

Use [`shadcn_ui`](https://pub.dev/packages/shadcn_ui) — the community Flutter port of shadcn/ui by Mariuti.

Bootstrap via `ShadApp.custom` wrapping `MaterialApp`, which allows shadcn and Material components to coexist. Icons come from `LucideIcons` (bundled in the package — no separate dependency).

Full component reference: [mariuti.com/flutter-shadcn-ui/llms.txt](https://mariuti.com/flutter-shadcn-ui/llms.txt)

## Alternatives Considered

| Option | Pros | Cons | Decision |
|--------|------|------|----------|
| **shadcn_ui** | Rich set (Card, Button, IconButton, Input, Select, Toast), LucideIcons bundled, theming, Material compat | Community package (not officially Flutter-team maintained) | **Accepted** |
| Raw Material widgets | Official, always available | More hand-rolled UI; inconsistent aesthetic | Rejected |
| flutter_shadcn (another port) | — | Less active maintenance, fewer components | Rejected |
| Custom design system | Full control | Overkill for a single-feature app | Rejected |

## Consequences

- `app/view/app.dart` uses `ShadApp.custom` wrapping `MaterialApp`.
- All icons use `LucideIcons.*` — no additional icon package needed.
- shadcn component conventions → [code_style.md](../rules/code_style.md#shadcnui).
- If the package API changes, only `app/view/app.dart` and individual component usages need updating — no architectural change.
