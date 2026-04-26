# Code Review: Phase 1 Foundation

**Score: 7/10** -- Solid greenfield foundation with good separation and clean architecture. Several security and correctness issues need fixing before production.

## Scope
- Files reviewed: 35 Dart, 28 TypeScript, 1 Prisma schema
- Focus: Security, correctness, architecture, code quality

## Critical Issues

### C1. Infinite retry loop in AuthInterceptor (auth_interceptor.dart)
The interceptor uses the same `_dio` instance to call `/auth/refresh`. If the refresh call itself returns 401, `onError` fires again, attempting another refresh -- infinite loop.
**Fix:** Use a separate Dio instance without the interceptor for refresh calls, or add a flag to skip retry on the refresh endpoint.

### C2. Evaluation logic has gaps (evaluation.service.ts:56-67)
`evaluateValue()` only checks `goodMin`/`goodMax` and `warningMax`. It ignores `warningMin`, `dangerMin`, `dangerMax` entirely. A value below `goodMin` but above `warningMax` (e.g., low blood pressure) would be classified as `danger` when it might be `warning`.
**Fix:** Implement full range checking using all 6 threshold fields. Add boundary edge-case handling for values at exact thresholds.

### C3. No rate limiting on auth endpoints (auth.controller.ts)
The plan specifies "Rate limiting on auth endpoints (throttler guard)" but `ThrottlerGuard` is not applied to `AuthController`. The global throttle (100/min) is too generous for auth. OTP/register/login endpoints are brute-force targets.
**Fix:** Add `@UseGuards(ThrottlerGuard)` with stricter limits (e.g., 5/min) on `AuthController`.

### C4. Refresh token not invalidated on rotation (auth.service.ts:75-87)
`refreshToken()` issues new tokens but never blacklists the old refresh token. An attacker who intercepts a refresh token can reuse it indefinitely.
**Fix:** Store refresh tokens in Redis with TTL. On rotation, delete the old token and verify the new one exists before issuing access tokens.

## High Priority

### H1. No metricType enum validation (create-health-metric.dto.ts)
`metricType` is a free-form string with only `@MaxLength(30)`. Users can submit arbitrary types like `"sql_injection"` or `"<script>"`. While the evaluation won't find thresholds, the data persists.
**Fix:** Add `@IsIn(['blood_pressure', 'heart_rate', 'blood_glucose', 'bmi', 'cholesterol', 'temperature'])` or create an enum.

### H2. No value range validation on metric values (create-health-metric.dto.ts)
`@IsObject()` allows arbitrary keys and values including negative numbers, extremely large numbers, or non-numeric values in the JSON. The backend trusts `Number()` conversion but doesn't enforce sanity limits.
**Fix:** Add custom validator that checks: (1) only expected fields for metric type, (2) values are positive numbers, (3) values within plausible physiological ranges.

### H3. `getLatestByUser` performs N+1 queries (health-metrics.service.ts:81-98)
6 sequential `findFirst` queries for each metric type. For each user dashboard load, this fires 6 DB round-trips.
**Fix:** Use a single raw SQL query with `DISTINCT ON` to get latest per type in one query.

### H4. GoRouter recreated on every auth state change (router.dart)
`ref.watch(authStateProvider)` inside the router provider means a new `GoRouter` instance is created on every auth state transition. This resets navigation stack and loses state.
**Fix:** Use `GoRouter.redirect` callback with `ref.listen` pattern instead of rebuilding the entire router.

### H5. Missing `@UseGuards(ThrottlerGuard)` globally
`ThrottlerModule` is imported in `AppModule` but `ThrottlerGuard` is not applied as a global guard. The throttler config has no effect.
**Fix:** Add `APP_GUARD` provider: `{ provide: APP_GUARD, useClass: ThrottlerGuard }`.

## Medium Priority

### M1. `_checkAuth` in AuthNotifier is sync-only check
Checks `isFirebaseAuthenticated` (Firebase local state) but doesn't verify backend token validity. User could have valid Firebase session but expired/revoked backend JWT. On app restart, user appears authenticated but API calls will fail.
**Fix:** On init, attempt `getProfile()` call; if 401, set `unauthenticated`.

### M2. AddMetricScreen leaks controllers on type change
`_initControllers()` calls `_controllers.clear()` but doesn't `dispose()` old controllers first. Memory leak on repeated type switching.
**Fix:** Dispose existing controllers before clearing the map.

### M3. CORS wildcard in production risk (main.ts:12-14)
`CORS_ORIGIN` defaults to `'*'`. If `CORS_ORIGIN` env var is not set in production, all origins are allowed with `credentials: true` -- a security anti-pattern.
**Fix:** Remove default `'*'` or throw if `CORS_ORIGIN` is not set when `NODE_ENV=production`.

### M4. Prisma schema lacks `@@index` on MetricThreshold
`EvaluationService.evaluate()` queries `metricThreshold` by `metricType + isActive` on every metric creation. No index exists.
**Fix:** Add `@@index([metricType, isActive])` to `MetricThreshold`.

### M5. `UpdateProfileDto` allows setting `avatarUrl` directly
The `avatarUrl` field accepts any URL via `@IsUrl()`. Users can set arbitrary URLs as avatar, potentially pointing to malicious content or tracking pixels. Plan specifies S3 upload via dedicated endpoint.
**Fix:** Remove `avatarUrl` from `UpdateProfileDto`. Only set via the dedicated avatar upload endpoint.

### M6. GlobalExceptionFilter may leak stack traces
When a non-HTTP exception occurs, the error message defaults to "Internal server error" (good), but the `message` variable from `(res as any).message` could be an array (NestJS validation pipe returns arrays). This may expose internal validation details.
**Fix:** Normalize `message` to always be string. If array, join or use first element.

## Low Priority

### L1. Hardcoded `apiBaseUrl` in AppConstants
`http://localhost:3000/api/v1` won't work on physical devices. Need env-based config (flavor/dart-define).

### L2. `AuthState` has unused import
`import 'package:cheks_api/cheks_api.dart'` in `auth_state.dart` is unused.

### L3. `MetricSparkline` receives single-point array
`metric_card.dart` passes `[metric]` which will render a dot, not a line. Comment says "needs history data" -- this is a known placeholder.

### L4. No `.env.example` found in repo root
Plan mentions `.env.example` but it wasn't found. `JWT_SECRET`, `FIREBASE_*`, `DATABASE_URL` are required but undocumented.

## Positive Observations

- Clean modular architecture: NestJS modules properly scoped, Flutter packages well-separated
- All files under 160 LOC -- excellent adherence to 200-line limit
- Prisma schema uses proper `@map` for snake_case DB columns
- Composite primary key `@@id([id, measuredAt])` correctly supports partitioning
- `ValidationPipe` with `whitelist: true` and `forbidNonWhitelisted: true` -- good DTO protection
- Secure token storage via `flutter_secure_storage`
- JWT strategy validates `type: 'access'` to prevent refresh token misuse as access token
- Good Vietnamese localization in Flutter enums from day 1

## Architecture Assessment

The modular monolith pattern is well-executed:
- Backend: Each NestJS module owns its controller/service/DTOs
- Flutter: Package-per-concern (core, api, auth, ui, charts) with app layer composition
- Prisma as single source of truth for types
- Riverpod for state management with clean provider composition

## Recommended Actions (Priority Order)

1. **Fix AuthInterceptor infinite loop** (C1) -- will crash app
2. **Implement refresh token blacklisting** (C4) -- security requirement
3. **Fix evaluation logic** (C2) -- incorrect health assessments are dangerous
4. **Add ThrottlerGuard as APP_GUARD** (H5 + C3) -- auth brute-force protection
5. **Add metricType enum validation** (H1) -- data integrity
6. **Fix GoRouter rebuild issue** (H4) -- UX-breaking on auth transitions
7. **Fix controller disposal leak** (M2) -- memory leak
8. **Optimize getLatestByUser query** (H3) -- N+1 on every dashboard load
