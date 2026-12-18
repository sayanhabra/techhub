# TechHub+ Flutter — Phase 5: Complete Authentication Implementation

**Status:** Verified (`build_runner`: clean; `dart format .`: clean; `flutter analyze`: 0 issues; `flutter test`: 63/63 passed; Live backend integration: `NOT TESTED` — local backend not running)

---

## 1. Implemented Features

- **Guest Mode & Optional Auth:** Users start in guest mode by default without forced sign-in walls and can access Home, Explore, Favorites, Profile preferences, and legal/about screens freely.
- **Email & Password Registration / Login:** Full validation aligned with FastAPI Pydantic constraints, password visibility toggle, keyboard-aware responsive layout, and loading/error feedback.
- **Session Restoration on Startup:** Validates stored credentials via `GET /api/v1/users/me`. Expired access tokens transparently trigger single-flight refresh (`POST /api/v1/auth/refresh`) and retry before deciding authentication status.
- **Logout & Account Deletion:** Supports `POST /api/v1/auth/logout` (always clearing local secure tokens even if the backend call fails) and `DELETE /api/v1/auth/account` with destructive confirmation.
- **Protected Route & Redirect Handling:** GoRouter guards `/profile/account`, preserving deep-link destinations across sign-in and preventing open redirects or redirect loops.
- **3-Language Auth Localization:** All Phase 5 UI labels, validation rules, dialogs, and error mappings translated across English (`en`), Bengali (`bn`), and Hindi (`hi`).

---

## 2. Architecture & Auth State Flow

Feature-first layout under `lib/features/auth/`:

- **`domain/`**:
  - `auth_user.dart`: Freezed `AuthUser` domain entity (`AuthUser.fromDto`).
  - `auth_state.dart`: Freezed `AuthState` with `AuthStatus` (`initializing`, `guest`, `authenticated`, `sessionExpired`), `user`, `isLoading`, `justSignedOut`, `errorCode`, `errorMessage`.
  - `auth_repository.dart`: `AuthRepository` contract + `SessionRestoreResult` (`SessionRestored`, `SessionGuest`, `SessionExpired`).
- **`data/`**:
  - `auth_api.dart` (+ `.g.dart`): Retrofit client exposing `register`, `login`, `refresh`, `logout`, `deleteAccount`, and `getCurrentUser` (`GET /api/v1/users/me`).
  - `auth_repository_impl.dart`: Integrates `AuthApi`, `TokenStorage` (`SecureTokenStorage`), and `guardApiCall`.
- **`presentation/`**:
  - `controllers/auth_controller.dart` (+ `.g.dart`): Keep-alive Riverpod 3.x `AuthController` guarding concurrent `initialize`, `login`, `register`, `logout`, and `deleteAccount` operations, plus `handleSessionExpired()`.
  - `screens/login_screen.dart`, `screens/register_screen.dart`, `screens/account_screen.dart`, `screens/auth_gate_screen.dart`.
  - `widgets/auth_form_helpers.dart`: `AuthFormValidators`, `AuthPasswordField`, `AuthErrorBanner`, `AuthBrandHeader`.

---

## 3. Backend Endpoints Integrated (`backend/API_CONTRACT.md`)

| Action | Method & Path | Request Schema | Response Schema |
|---|---|---|---|
| Register | `POST /api/v1/auth/register` | `RegisterRequest` (`email`, `password` >= 8, `full_name` >= 2, `device_name?`) | `TokenPairResponse` (`201`) |
| Login | `POST /api/v1/auth/login` | `LoginRequest` (`email`, `password`, `device_name?`) | `TokenPairResponse` (`200`) |
| Refresh | `POST /api/v1/auth/refresh` | `RefreshRequest` (`refresh_token`, `device_name?`) | `TokenPairResponse` (`200`) |
| Profile / Restore | `GET /api/v1/users/me` | Bearer JWT | `UserPublicDto` (`200`) |
| Logout | `POST /api/v1/auth/logout` | Bearer JWT + `LogoutRequest` (`refresh_token`) | `MessageResponse` (`200`) |
| Delete Account | `DELETE /api/v1/auth/account` | Bearer JWT | `MessageResponse` (`200`) |

**Documented Backend Gaps (Not Fabricated):**
- Mobile/OTP login, password reset / forgot password, and social login are not implemented in the backend (`PROJECT_STATUS.md`) and were intentionally omitted from Flutter UI.

---

## 4. Token Lifecycle & Security Controls

- Stored exclusively in `FlutterSecureStorage` via `SecureTokenStorage` (`techhub_access_token`, `techhub_refresh_token`); never written to `SharedPreferences` and never printed in logs.
- **Startup validation:** Presence of tokens alone does **not** grant `authenticated` state; `GET /api/v1/users/me` must succeed (with automatic refresh if the access token expired).
- **Offline resilience:** On transient offline/timeout failures during cold start, stored tokens are preserved for later retry while the app enters usable guest mode (`AuthStatus.guest`).
- **Permanent rejection / expiry:** `401`/`403` during restore or unrecoverable refresh failure clears local tokens, transitions to `AuthStatus.sessionExpired` (which counts as unauthenticated guest access), and surfaces `sessionExpiredMessage`.
- **Logout safety:** If `/auth/logout` fails due to network or server outage, the `finally` block still clears local secure storage and enters `AuthStatus.guest`.

---

## 5. Router Protection & Guest vs Authenticated Access

Configured in [lib/core/routing/app_router.dart](../lib/core/routing/app_router.dart) using a single persistent `GoRouter` (`appRouterProvider`) bound to `authControllerProvider` via `refreshListenable`:

- **Public Routes (Guest & Member):** `/home`, `/explore`, `/favorites`, `/profile`, `/profile/settings`, `/profile/privacy`, `/profile/terms`, `/profile/about`, `/tools/:slug`, `/design-system`, `/login`, `/register`.
- **Protected Route:** `/profile/account` (`AccountScreen` wrapped in `AuthGateScreen`).
- **Redirect Flow:**
  1. Guest opens `/profile/account` -> redirected to `/login?redirect=%2Fprofile%2Faccount`.
  2. Signing in on `/login?redirect=...` or `/register?redirect=...` restores the sanitized in-app destination (rejecting external URLs, `//` protocol-relative paths, or auth loops).
  3. Signing out / deleting account from `/profile/account` marks `justSignedOut: true` and returns cleanly to `/home` in guest mode.

---

## 6. Localization (`en`, `bn`, `hi`)

Added 48 synchronized auth keys to [app_en.arb](../lib/l10n/app_en.arb), [app_bn.arb](../lib/l10n/app_bn.arb), and [app_hi.arb](../lib/l10n/app_hi.arb) with 100% key parity verified by automated tests.

---

## 7. Verification & Test Results

- `dart run build_runner build --delete-conflicting-outputs`: **PASS**
- `dart format .`: **PASS** (`91 files`)
- `flutter analyze`: **PASS** (`No issues found!`)
- `flutter test -r expanded`: **PASS** (**63/63 tests passed**) across:
  - Phase 5 controller unit tests (`test/features/auth/auth_controller_test.dart`): initial guest state, login, error handling, registration + 409 conflict, logout fallback clearing, refresh on restore, refresh failure cleanup, duplicate concurrent login guard, and `deleteAccount`.
  - Phase 5 widget tests (`test/features/auth/auth_screens_test.dart`): login & register validation, password visibility toggle, loading indicator, Bengali & Hindi rendering, light & dark themes, open-redirect sanitization.
  - Phase 5 router tests (`test/features/auth/auth_router_test.dart`): public guest access, protected route redirect & post-login restoration, logout navigation to `/home`, Login -> Register -> Guest navigation.
  - All Phase 2, Phase 3, and Phase 4 test suites.
- **Live Backend Integration Test:** **NOT TESTED** — local FastAPI backend (`http://127.0.0.1:8000/health/live`) was not running during verification; all tests used controlled `MockHttpClientAdapter` transport responses.

---

## 8. Known Limitations

- No backend endpoints exist yet for password reset, mobile OTP login, or social OAuth; only email/password auth and account deletion are wired.
- `google_fonts` offline test warning when `allowRuntimeFetching = false` remains until `.ttf` font assets are bundled locally before release.
