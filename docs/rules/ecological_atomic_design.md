# Ecological Atomic Design

> **Why this pattern?** See [ADR-003](../adr/ADR-003-ui-architecture-ecological-atomic-design.md).

## Hierarchy

```mermaid
graph TD
    A[Atomic Tokens] --> B[Base Elements]
    B --> C[Components]
    C --> D[Widgets]
    D --> E[Wireframes]
    E --> F[X-Pages]
```

| Layer | Stage | Atomic Equiv. | Description | Examples |
|-------|-------|---------------|-------------|----------|
| **Atomic Tokens** | Pioneer | Atoms (partial) | Fundamental visual tokens | URLs, icons, formatters |
| **Base Elements** | Pioneer | Atoms | Simple functional UI elements | Buttons, form fields, loaders |
| **Components** | Intermediate | Molecules | Combinations of base elements | Calendars, checklists, cards |
| **Widgets** | Intermediate | Organisms | Complex independent UI modules | Progress indicators, PIN fields |
| **Wireframes** | Climax | Templates | Page layout/structure templates | Page templates, layouts |
| **X-Pages** | Climax | Pages | Final screens with real data + logic | Feature pages |

## Guidance

- Build bottom-up: tokens → elements → components → widgets → wireframes → pages.
- Each layer only depends on layers below it.
- Lower layers are more reusable; higher layers are more specific.
