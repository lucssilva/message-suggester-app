# AI Message Suggester — PRD

**Version:** 1.1 | **Scope:** Mobile App (Test Submission)

---

## 1. Purpose & Goals

AI-powered gift card message suggester. Users provide `occasion` + `relationship` to get 2–3 personalized suggestions.

- **Frontend**: Flutter app with loading, success, and error states.
- **Backend**: Node.js API with LLM integration (OpenAI/Gemini) and fallback logic.
- **Improved Features**: On-device AI (autocomplete + guardrails) and `pt-BR` support.

## 2. API Contract

**`POST /v1/suggestions`** (`application/json`)
- **Request**: `{ "occasion": "string", "relationship": "string" }`
- **Response (200)**: `{ "suggestions": ["msg1", "msg2", "msg3"] }`
- **Errors**: 
  - `400`: Validation (missing inputs).
  - `429`: Rate limit (includes `retryAfter`).
  - `503`: Fallback trigger (LLM failure/timeout).

## 3. Feature Specifications

### 3.1 Input & UI
- **Controls**: Dropdowns/chips for presets (Birthday, Friend, etc.) + free-text "Other" (max 50 chars).
- **Cards**: `ShadCard` with Copy and Share (native) actions.
- **Internationalization**: Auto-detects `pt_BR` vs default `en`.
- **Loading**: Disabled button + spinner during network calls.

### 3.2 On-Device AI (flutter_gemma)
- **Autocomplete**: Shows 3–4 context-aware hints while typing in free-text fields.
- **Guardrails**: Local validation blocks prompt injection or inappropriate content before hitting the backend.

## 4. Acceptance Criteria

- [ ] **End-to-End**: Birthday + Friend flow works (Backend → LLM → UI).
- [ ] **Resilience**: Handled network failures and 503 LLM timeouts with safe fallbacks.
- [ ] **UX**: Visual feedback for all states (loading/error/success); no raw error stacks.
- [ ] **Polish**: Copy/Share actions work; Splash screen branding; Localized strings.
- [ ] **Clean Code**: SOLID separation (UI, Bloc, Data); Base URL configurable via flavors.
