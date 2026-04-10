# Code Style

Based on official Flutter/Dart standards + [`very_good_analysis`](https://pub.dev/packages/very_good_analysis).

## Analysis Options

Configured in `analysis_options.yaml` at project root (includes `very_good_analysis`).

**Customizations:**
- `omit_obvious_property_types: true`
- `type_annotate_public_apis`: disabled (rapid prototyping)
- `public_member_api_docs`: disabled

## Conventions

### Omit types in overrides

Type is defined in parent class and cannot change. IDE provides type info.

```dart
// Preferred
@override
Widget build(context) { ... }

// Avoid
@override
Widget build(BuildContext context) { ... }
```

### Prefer expression functions

Use `=>` for simple returns, especially in `build` methods.

```dart
// Preferred: expression
@override
Widget build(context) => Scaffold(
  body: Center(child: Text('Hello')),
);

// OK: block when logic is needed
@override
Widget build(context) {
  final theme = Theme.of(context);
  return Scaffold(body: Center(child: Text('Hello', style: theme.textTheme.bodyLarge)));
}
```

> Never put heavy operations (API calls, complex computations) in `build`.

## Best Practices

1. Follow [Effective Dart](https://dart.dev/guides/language/effective-dart).
2. Prefer immutable state and `final` variables.
3. Use `async`/`await` over raw Futures.
4. Split large widgets into smaller components per [Ecological Atomic Design](ecological_atomic_design.md).

## shadcn_ui

> **Decision:** [ADR-006](../adr/ADR-006-ui-components-shadcn-flutter.md)

Bootstrap via `ShadApp.custom` wrapping `MaterialApp` so shadcn and Material components coexist.

**Preferred components for this project:**

| Need | Component |
|------|-----------|
| Suggestion card | `ShadCard` |
| Primary action button | `ShadButton` |
| Icon-only action (copy, share) | `ShadIconButton` |
| Text form field | `ShadInput` |
| Preset selector | `ShadSelect` |
| Icons | `LucideIcons` (bundled — no separate import) |
| Toasts / feedback | `ShadToaster` |

Do not mix shadcn components with raw Material equivalents for the same UI role (e.g., don't use `ElevatedButton` alongside `ShadButton`).
