# TechHub+ Flutter — Phase 4: Production-Ready API Foundation

**Status:** Verified (`dart format`: clean; `flutter analyze`: 0 issues; `flutter test`: 47/47 passed)  
**Backend Reference:** [API_CONTRACT.md](../../backend/API_CONTRACT.md), [PROJECT_STATUS.md](../../backend/PROJECT_STATUS.md), [SECURITY_CHECKLIST.md](../../backend/SECURITY_CHECKLIST.md)

---

## 1. Architecture Overview

Phase 4 establishes the centralized networking, encrypted credential persistence, typed error mapping, and Retrofit/Riverpod 3.x foundation without building authentication UI or wiring full feature screens yet:

- **`lib/core/config/app_config.dart`**: Compile-time environment configuration (`--dart-define=APP_ENV`, `--dart-define=API_BASE_URL`), timeout settings, logging toggle, and HTTPS enforcement in production.
- **`lib/core/network/api_endpoints.dart`**: Endpoint path constants synchronized with `backend/API_CONTRACT.md` plus `isRefreshExcluded` helper (`/auth/login`, `/auth/register`, `/auth/refresh`).
- **`lib/core/storage/secure_token_storage.dart`**: `TokenStorage` interface and `SecureTokenStorage` implementation using `FlutterSecureStorage` (`AndroidOptions` + iOS Keychain `first_unlock`).
- **`lib/core/network/api_error_model.dart`**: Freezed + JSON models (`ApiErrorDetail`, `ApiErrorEnvelope`) matching FastAPI's `{"error": {"code", "message", "details", "request_id"}}` envelope.
- **`lib/core/network/api_exceptions.dart`**: Typed `ApiException` and `ApiExceptionType` covering HTTP `400`, `401`, `403`, `404`, `409`, `422`, `429` (`Retry-After`), `500`/`502`/`503`, timeouts, offline errors, and cancellation.
- **`lib/core/network/api_interceptors.dart`**: `AuthInterceptor` (single-flight refresh + Bearer attachment), `ErrorMappingInterceptor`, and `SafeLoggingInterceptor` (token-redacted dev logging).
- **`lib/core/network/dio_client.dart`**: Single centralized `createDioClient(...)` factory and `guardApiCall<T>(...)` repository wrapper.
- **`lib/core/network/auth_models.dart`**: Freezed + JSON auth DTOs (`RegisterRequest`, `LoginRequest`, `RefreshRequest`, `LogoutRequest`, `UserPublicDto`, `TokenPairResponse`, `MessageResponse`) and `PaginatedResponse<T>`.
- **`lib/core/network/network_providers.dart`**: Riverpod 3.x `@Riverpod(keepAlive: true)` providers (`appConfigProvider`, `tokenStorageProvider`, `httpClientAdapterOverrideProvider`, `dioProvider`, `authApiProvider`, `catalogApiProvider`, `catalogRepositoryProvider`).
- **Retrofit Foundation Clients:**
  - `lib/features/auth/data/auth_api.dart` (`AuthApi`)
  - `lib/features/catalog/data/catalog_models.dart`, `catalog_api.dart` (`CatalogApi`), and `catalog_repository.dart` (`CatalogRepository`)

---

## 2. Dependencies and Compatibility

### Runtime
| Package | Constraint (`pubspec.yaml`) | Resolved Version |
|---|---|---|
| `dio` | `^5.11.1` | `5.11.1` |
| `retrofit` | `^4.10.0` | `4.10.0` |
| `flutter_secure_storage` | `^11.2.0` | `11.2.0` |
| `freezed_annotation` | `^3.1.0` | `3.1.0` |
| `json_annotation` | `^4.12.0` | `4.12.0` |

### Dev / Code Generation
| Package | Constraint (`pubspec.yaml`) | Resolved Version |
|---|---|---|
| `retrofit_generator` | `^10.3.4` | `10.3.4` |
| `json_serializable` | `^6.15.2` | `6.15.2` |
| `freezed` | `^4.0.0-dev.3` | `4.0.0-dev.3` |
| `build_runner` | `^2.15.1` | `2.15.1` |
| `riverpod_generator` | `^4.0.10` | `4.0.10` |

> **Version Compatibility Note:** `freezed 4.0.0-dev.3` was selected because `freezed <=3.2.5` depends on `analyzer <11.0.0` (conflicting with `riverpod_generator 4.0.10`'s `analyzer 13.0.0`), while stable `freezed >=4.0.0` requires Dart SDK `>=3.13.0` (project SDK is Dart `3.12.0`).

---

## 3. Environment & Dio Configuration

### Environment Switching (`AppConfig.fromEnvironment`)
- **Development (Android Emulator default):** `flutter run` -> `http://10.0.2.2:8000/api/v1`
- **Development (Physical Device LAN):** `flutter run --dart-define=API_BASE_URL=http://192.168.1.42:8000/api/v1`
- **Production:** `flutter build apk --dart-define=APP_ENV=prod --dart-define=API_BASE_URL=https://api.yourdomain.com/api/v1`
  - Throws `StateError` if `API_BASE_URL` is omitted or does not start with `https://` when `APP_ENV=prod`.
  - Disables HTTP logging automatically in production (`enableHttpLogging: false`).

### Centralized Dio Client (`createDioClient`)
- Single shared instance provided by `dioProvider` (`keepAlive: true`) and disposed via `ref.onDispose(client.close)`.
- Timeouts: `connectTimeout = 15s`, `receiveTimeout = 30s`, `sendTimeout = 30s`.
- Headers & Payload: `Content-Type: application/json`, `Accept: application/json`, `ResponseType.json`.
- Supports per-request `CancelToken` cancellation (`CatalogApi`, `CatalogRepository`).
- Uses `AppConfig.rootBaseUrl` if callers later hit root `/health/live` or `/health/ready` outside `/api/v1`.

---

## 4. Token Lifecycle & Single-Flight Refresh

### Storage (`SecureTokenStorage`)
- Persists `techhub_access_token` and `techhub_refresh_token` exclusively in `FlutterSecureStorage` (`SharedPreferences` is never used for credentials).
- Exposes `saveAccessToken`, `saveRefreshToken`, `saveTokens`, `getAccessToken`, `getRefreshToken`, `clearTokens`, and `hasTokens`.
- Token values are never logged or printed anywhere in interceptors or exceptions.

### Refresh Flow (`AuthInterceptor`)
1. **Request Injection:** Attaches `Authorization: Bearer <access_token>` to requests unless marked `_skipAuthHeader` or targeting `/auth/login`, `/auth/register`, or `/auth/refresh`.
2. **Single-Flight Concurrency:** When multiple parallel requests receive `401` simultaneously, `_getOrRefreshAccessToken` shares one in-flight `Future<String?>? _refreshInFlight` across all callers, sending only **one** `POST /api/v1/auth/refresh` request.
3. **Token Rotation Guard:** Both the new `access_token` and the rotated `refresh_token` returned by `TokenPairResponse` are saved immediately. Late-arriving requests that failed with the superseded access token compare against stored tokens and reuse the newly stored token instead of triggering a duplicate refresh (preventing backend reuse-detection revocation).
4. **Loop Prevention:** Requests are retried at most once (`_authRetried: true`), refresh calls carry `_skipAuthRefresh: true`, and `401` responses from `/auth/login`, `/auth/register`, and `/auth/refresh` never invoke refresh.
5. **Unrecoverable Failure Cleanup:** If no refresh token is available or `/auth/refresh` fails with `400`, `401`, `403`, or `422`, `clearTokens()` clears stored tokens and invokes `onSessionExpired` so callers can reset auth state.

---

## 5. Error Handling (`ApiException`)

`ErrorMappingInterceptor` + `guardApiCall` normalize failures into `ApiException`:
- **Status Codes:** `400` (`badRequest`), `401` (`unauthorized`), `403` (`forbidden`), `404` (`notFound`), `409` (`conflict`), `422` (`validationError` with structured `details`), `429` (`rateLimited` with parsed numeric or HTTP-date `Retry-After` `Duration`), `500`/`502`/`503` (`serverError`).
- **Transport Failures:** `connectionTimeout`, `receiveTimeout`, `transformTimeout`, `sendTimeout`, `connectionError`/`SocketException` (`noInternet`), `cancel` (`cancelled`).
- **Server Error Safety:** `5xx` responses strip internal validation/stack payloads (`details: null`) and sanitize messages containing backend traceback/ORM markers before reaching UI layers. `requestId` is preserved from `error.request_id` or the `X-Request-ID` header.

---

## 6. Code Generation, Analysis & Test Commands

```powershell
# Regenerate Freezed, JSON serializable, Retrofit, and Riverpod files
dart run build_runner build

# Format & static analysis
dart format lib/core/config lib/core/network lib/core/storage lib/features/auth lib/features/catalog/data test/core/network
flutter analyze

# Execute full unit + widget test suite
flutter test -r expanded
```

### Verified Phase 4 Results
- `dart run build_runner build`: **PASS** (`Built with build_runner/aot in 60s; wrote 21 outputs`)
- `dart format ...`: **PASS** (`25 files`, 0 unformatted changes remaining)
- `flutter analyze`: **PASS** (`No issues found! (ran in 3.0s)`)
- `flutter test -r expanded`: **PASS** (**47/47 tests passed**, including all Phase 2, Phase 3, and Phase 4 tests using controlled `MockHttpClientAdapter` and `FlutterSecureStorage.setMockInitialValues`)
