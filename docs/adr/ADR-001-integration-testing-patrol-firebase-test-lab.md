# ADR-001: Integration Testing — Patrol + Firebase Test Lab

**Status:** Accepted
**Date:** 2026-04-10
**Deciders:** Mobile Team

---

## Context

The project needs integration and end-to-end tests that run against real device conditions, including network interactions, platform permissions, and OS-level UI (notifications, permission dialogs, biometrics).

Flutter's built-in `integration_test` package can drive widget interactions but cannot interact with native OS dialogs or platform-level UI. Automated execution on real hardware at scale requires a cloud device farm.

## Decision

Use **[Patrol](https://patrol.leancode.co/)** as the integration test framework, executed on **[Firebase Test Lab](https://firebase.google.com/docs/test-lab)** real-device farm.

## Alternatives Considered

| Option | Pros | Cons | Decision |
|--------|------|------|----------|
| `flutter integration_test` only | Built-in, no extra deps | No native UI interaction, no real-device farm | Rejected |
| Appium | Mature, multi-platform | Slow, external process, complex setup for Flutter | Rejected |
| Maestro | Simple YAML syntax | No Dart-native, limited Flutter widget finders | Rejected |
| **Patrol + Firebase Test Lab** | Dart-native, native UI automation, real devices | Requires `patrol_cli` setup | **Accepted** |

## Consequences

### What changes
- Integration tests live in `integration_test/` and are written with Patrol's `patrolTest()` and `$` finder API.
- `patrol_cli` is used to build and run tests locally and in CI.
- Firebase Test Lab runs tests on real Android/iOS devices via `gcloud firebase test` or the Firebase console.
- The `patrol` package is added to `dev_dependencies`; `patrol_cli` is installed as a dev tool.

### Constraints
- Patrol requires `minSdkVersion 21` on Android and iOS 13+ for native automation.
- Firebase Test Lab billing applies beyond the free quota (Spark plan: limited free/day).
- Patrol's `NativeAutomator` (for OS dialogs) requires enabling in `AndroidManifest.xml` and `Info.plist`.

## Setup Reference

### pubspec.yaml

```yaml
dev_dependencies:
  patrol: ^3.x.x
  integration_test:
    sdk: flutter
```

### Test file convention

```dart
// integration_test/suggestions_test.dart
import 'package:patrol/patrol.dart';

void main() {
  patrolTest(
    'Birthday + Friend flow returns suggestions',
    ($) async {
      await $.pumpWidgetAndSettle(const App()));
      await $(#occasionDropdown).tap();
      await $('Birthday').tap();
      await $(#relationshipDropdown).tap();
      await $('Friend').tap();
      await $('Get Suggestions').tap();
      await $.waitUntilVisible(find.byType(SuggestionCard));
    },
  );
}
```

### Running locally

```bash
patrol test --target integration_test/suggestions_test.dart
```

### Firebase Test Lab (CI)

```bash
patrol build android --target integration_test/suggestions_test.dart
gcloud firebase test android run \
  --type instrumentation \
  --app build/app/outputs/apk/debug/app-debug.apk \
  --test build/app/outputs/apk/androidTest/debug/app-debug-androidTest.apk \
  --device model=Pixel6,version=33,locale=en,orientation=portrait
```

## Coverage Scope

Integration tests using this stack must cover:

| Test ID | Scenario |
|---------|----------|
| IT-001 | Happy path: Birthday + Friend → 2–3 suggestion cards rendered |
| IT-002 | Loading state visible while API call in-flight |
| IT-003 | Error 400 → validation error message displayed |
| IT-004 | Error 429 → rate-limit message displayed |
| IT-005 | Network toggle off → connectivity error displayed |

> Unit and widget tests remain as defined in [ARCHITECTURE.md](../ARCHITECTURE.md). Integration tests are additive, not replacements.

## References

- [Patrol docs](https://patrol.leancode.co/docs)
- [Firebase Test Lab Flutter guide](https://firebase.google.com/docs/test-lab/flutter/integration-testing-with-flutter)
- [patrol_cli GitHub](https://github.com/leancodepl/patrol)
