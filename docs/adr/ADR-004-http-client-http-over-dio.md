# ADR-004: HTTP Client — `http` over `dio`

**Status:** Accepted
**Date:** 2026-04-10
**Version:** 1.0
**Deciders:** Mobile Team

---

## Context

The app makes a single API call (`POST /v1/suggestions`). An HTTP client is needed to build the request, handle responses, and surface errors.

## Decision

Use the [`http`](https://pub.dev/packages/http) package.

## Alternatives Considered

| Option | Pros | Cons | Decision |
|--------|------|------|----------|
| **`http`** | Minimal, official Dart team, easy to mock in tests | No built-in interceptors or retry | **Accepted** |
| `dio` | Interceptors, retry, cancellation, form data | Heavy for a single endpoint; interceptors unused | Rejected |
| `Dio` + custom interceptors | Full control | Overkill; adds complexity with no benefit here | Rejected |
| Raw `dart:io` `HttpClient` | No deps | Verbose, harder to mock | Rejected |

## Consequences

- `SuggestionsApiClient` takes an `http.Client` via constructor injection — easy to mock in unit tests.
- No interceptors, retry logic, or cancellation tokens. If multiple endpoints are added later, revisit this decision.
- Error handling is explicit in `SuggestionsApiClient` (switch on `response.statusCode`).
