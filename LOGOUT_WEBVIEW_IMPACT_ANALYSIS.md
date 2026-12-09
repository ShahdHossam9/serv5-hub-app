# Logout & Legacy Website WebView Impact Analysis

**Date:** 2026-12-06  
**Scope:** Logout and Legacy Website WebView only. Password recovery/reset and unrelated features were excluded.  
**Mode:** Read-only audit; no source files were modified.

## 1. Executive Summary

Logout is initiated from the profile screen. The flow calls the remote logout endpoint first, then clears local session data only if the repository call succeeds. On success, the profile listener navigates to Login. On server rejection, timeout, or offline failure, the Cubit emits `AuthLogoutFailure`, the profile shows a snackbar, and the local session remains authenticated with its tokens and cached user intact. The safest minimal change is to make remote revocation best effort and clear local session state regardless of the remote result.

The legacy WebView is opened by a button on Home and loads the hardcoded HTTPS URL `https://sup.serv5.net/admin/timesheets/timekeeping`. The route is not in the router's protected-route set, so the app's GoRouter redirect does not block unauthenticated direct navigation to it. The WebView accepts all `http` and `https` navigation requests and renders them in the WebView; it blocks other schemes. It has loading progress, main-frame failure UI, retry, and back-navigation behavior. Flutter code does not explicitly pass website credentials or clear website cookies/storage. Whether the external site enforces authentication and whether its session persists are **Not Verified**.

## 2. Logout Flow Analysis

### Entry and call chain

1. `ProfileView` (`lib/features/profile/presentation/view/profile_view.dart:155-173`) displays the logout tile and opens a confirmation dialog. Confirm calls `context.read<AuthCubit>().logout()`.
2. `AuthCubit.logout()` (`lib/features/auth/presentation/manager/auth_cubit.dart:139-161`) sets its duplicate-call guard, emits `AuthLoggingOut`, awaits `LogoutUseCase`, then calls `_clearSession()`. It emits `AuthLoggedOut` only after both complete. Failures emit `AuthLogoutFailure` and return `false`.
3. `LogoutUseCase.call()` (`lib/features/auth/domain/usecases/logout_usecase.dart:3-8`) delegates to `AuthRepo.logout()`.
4. `AuthRepoImpl.logout()` (`lib/features/auth/data/repo/auth_repo_impl.dart:44-53`) calls the remote data source and rethrows `Failure`; other exceptions are wrapped as `ServerFailure`.
5. `AuthRemoteDataSourceImpl.logout()` (`lib/features/auth/data/datasource/auth_remote_data_source.dart:102-110`) calls `ApiService.post` with `ApisEndpoints.logout` (`auth/logout`). The API service attaches the current bearer token for this non-public endpoint. An `Either.Left` is thrown as a `Failure`.
6. `_clearSession()` delegates to `AuthSessionManager.clearSession()`.

### Local storage and authentication-state changes

- Access token and expiry, refresh token and expiry, and visitor token are stored by `TokenStorageService` using `FlutterSecureStorage`. `clearTokens()` at `lib/core/network/tocken_storage_service.dart:258-269` clears the access/refresh tokens and their expiry values, plus the in-memory caches. It does **not** clear the visitor token; that is not an authenticated access/refresh credential.
- `AuthSessionManager.clearSession()` (`lib/core/network/auth_session_manager.dart:299-315`) immediately increments `_sessionEpoch`, sets `_isAuthenticated = false`, sets `_accessToken`, `_userRole`, and `_cachedUserJson` to null, and marks initialization complete. It then clears secure tokens; sets `StorageKeys.isLoggedIn` false; removes persisted role, cached user JSON, and guest-session flag; and notifies listeners.
- Thus, on the successful remote path, the API revocation request happens first; local in-memory state is invalidated and disk state is removed only after the remote call returns successfully.

### Outcomes

| Scenario | Observed behavior |
|---|---|
| Remote logout succeeds | `ApiService` returns `Right`; repository/use case complete; session manager clears local state; Cubit emits `AuthLoggedOut`; `ProfileView` calls `context.go(AppRoutes.login)` (`profile_view.dart:71-78`). |
| Remote returns HTTP/API failure | `ApiService` converts the error to `Left(Failure)`; data source/repository propagate it; Cubit emits `AuthLogoutFailure`; local `clearSession()` is skipped; profile shows a snackbar and remains on Profile. |
| Offline/network failure | Same failure path as above. Since local cleanup follows successful remote completion, credentials remain stored and the manager remains authenticated. |
| Timeout | No explicit connect/send/receive timeout is supplied in `ApiService`'s default `BaseOptions` (`lib/core/network/api_service.dart:125-148`). With a custom Dio, timeout behavior depends on its configuration. If a request eventually fails with a timeout exception, the same remote-failure path leaves local credentials in place. Exact elapsed time is **Not Verified**. |
| Local cleanup storage error | `TokenStorageService` suppresses secure-storage deletion errors, but `SharedPrefsHelper` writes/removes are awaited without local catches. A preferences exception can interrupt `clearSession()` before its final `notifyListeners()`. This edge case is not covered by the observed logout UI path. |

### Refresh/interceptor race

- `ApiService` attaches access tokens and may refresh on expiry or retry after a 401 (`lib/core/network/api_service.dart:150-270`). Its refresh operation records the session epoch and checks that epoch/authenticated state before accepting the refresh response (`api_service.dart` refresh implementation; `AuthSessionManager.updateRefreshedTokens`).
- Once `clearSession()` runs, it increments the epoch and clears memory/storage. A refresh that started under the old epoch is rejected by `updateRefreshedTokens`, so that in-flight refresh is designed not to restore the old session.
- The current remote-first ordering means this protection does not help when logout itself fails: `clearSession()` is never reached, so the prior session remains available to requests and refresh logic.
- **Assessment:** No confirmed path was found where a refresh that began before successful local logout can re-authenticate the session after the epoch changes. Concurrency behavior under real platform storage and network scheduling was not runtime-tested.

### Navigation after logout

- On success, `ProfileView` explicitly uses `context.go('/login')`. `GoRouter` is also configured with `AuthSessionManager` as its `refreshListenable` when resolved; successful local clearing should cause the redirect policy to reevaluate.
- If remote logout fails, there is no navigation: failure is displayed and the current profile route remains open.
- `context.go` is the existing replacement-style navigation call; exact back-stack behavior should be confirmed in a navigation test. No logout navigation test was located in the inspected test search.

## 3. WebView Flow Analysis

### Entry and route/auth handling

- The visible entry is the Home “website check-in” button in `lib/features/home/presentation/view/home_view.dart:109-127`. It calls `context.pushNamed(AppRoutes.legacyWebsiteCheckInName)`.
- Route path/name are defined in `lib/core/navigation/app_routes.dart:18-19`.
- Registration in `lib/core/navigation/app_routing.dart:399-407` builds a `LegacyWebsiteCubit`, calls `load()`, and displays `LegacyWebsiteView`.
- `AppRouter.evaluateRedirect()` checks only the paths in `protectedRoutes` (`app_routing.dart:129-145`). `AppRoutes.legacyWebsiteCheckIn` is absent. An unauthenticated deep link to this Flutter route is therefore not rejected by this redirect. The Home button itself is only visible in the authenticated Home flow, but that does not protect external/deep-link entry.

### Controller initialization and navigation

- `LegacyWebsiteCubit` creates a `WebViewController` in its constructor (`lib/features/legacy_website/presentation/manager/legacy_website_cubit.dart:9-14`).
- `_configureController()` enables `JavaScriptMode.unrestricted` and installs a `NavigationDelegate` (`legacy_website_cubit.dart:23-59`).
- `onNavigationRequest` parses the URL and allows any URL whose scheme is `http` or `https`; other schemes are prevented (`:28-35`). There is no host allowlist and no external-launcher handoff. Links and HTTP(S) redirects are therefore handled within the WebView. Whether every platform redirect is surfaced identically through this delegate is **Not Verified**.
- `load()` starts the hardcoded HTTPS URL and catches `PlatformException` (`:62-77`). `onPageStarted`, `onProgress`, `onPageFinished`, and main-frame `onWebResourceError` update Cubit state (`:36-57,94-110`).
- `LegacyWebsiteView` shows a linear progress indicator while loading and an error overlay with retry when status is failure (`lib/features/legacy_website/presentation/view/legacy_website_view.dart:43-101`). It handles system/app-bar back by first asking the WebView to go back and then popping the Flutter route (`:23-28,109-115`).
- Subresource errors are intentionally ignored unless `isForMainFrame` is true (`legacy_website_cubit.dart:53-56`). This is a UI policy, not evidence of a security bypass.

### Credentials, cookies, session and disposal

- The Flutter code does not set cookies, inject JavaScript credentials, add authorization headers, or pass the `ApiService` bearer token to the WebView. `loadRequest` receives only the URL.
- The app code does not call a cookie manager or clear cache/local storage. The `webview_flutter` package and native WebView platform may maintain cookies/site data independently of `TokenStorageService`. Actual cookie persistence and the website's login state are **Not Verified** without device/platform testing and website access.
- `LegacyWebsiteCubit` does not override `close()` and there is no explicit controller disposal call. The controller is owned by the route-scoped Cubit and the `WebViewWidget` is removed when its route leaves; the package/platform view's native disposal lifecycle is managed externally. Whether any native resources persist beyond widget removal is **Not Verified**. No explicit project-owned stream/listener resource leak was confirmed.
- JavaScript is unrestricted for the external site. Whether the site requires it, how it handles untrusted content, or what origins it redirects to are **Not Verified**.

### External website authorization boundary

- The embedded URL points to `/admin/timesheets/timekeeping` on `sup.serv5.net`. The Flutter code does not establish that this host authenticates the user or checks the user's role.
- A Flutter route guard can only restrict app navigation; it cannot replace website-side authentication and authorization. The external website must enforce its own access controls for the timesheet resource.
- Website login, authorization, redirects, cookie policy, logout endpoint behavior, and whether the page can be used by an unauthenticated visitor are **Not Verified**. No website/backend access was used for this audit.

## 4. Logout-WebView Interaction Analysis

- In normal UI, WebView is pushed from Home, and logout is initiated from Profile. There is no logout control within `LegacyWebsiteView`, and its scaffold does not show the app's bottom navigation. Directly logging out while the WebView is foregrounded is therefore not exposed through the inspected standard UI flow.
- If app logout is triggered while the WebView route is still in the navigation state, the success listener calls `context.go('/login')`; this navigates away from the WebView route. The route-scoped Cubit/widget will leave the active UI. Exact native WebView teardown and whether the old route remains restorable are **Not Verified**.
- If logout fails under current behavior, local tokens remain, and the app remains authenticated. If a WebView remains open, its page is unaffected by the Flutter failure.
- A Flutter logout does not clear WebView cookies or website storage. If the site established a persistent web session, it may remain available after app token cleanup. This is a **potential risk**, not a confirmed exposure: site session configuration and native cookie-store behavior are **Not Verified**.
- The router's guard omission means that a session invalidation while the legacy route is current may not redirect away from that route. The current `evaluateRedirect` only redirects unauthenticated users when the current location matches the protected list (or a task subpath). This is independent of whether the website performs its own auth check.
- Clearing cookies/cache would log out other site sessions in the shared WebView cookie store and can discard site preferences/data. No clearing behavior is recommended until product/backend owners confirm that the website session is meant to be coupled to app logout and identify the correct scope/domain.

## 5. Confirmed Issues vs Potential Risks

### Confirmed from Flutter code

1. **Local logout is conditional on remote success.** `AuthCubit.logout()` calls `_clearSession()` only after `LogoutUseCase` returns. Network/server failures leave local authentication state and tokens intact.
2. **Legacy Website route is not protected by the app redirect.** It is missing from `protectedRoutes`; the Home entry is not a substitute for guarding direct navigation.
3. **WebView accepts all HTTP and HTTPS destinations inside itself.** It has a scheme filter but no origin allowlist or external-browser handling.
4. **Flutter does not pass its bearer token or explicitly manage WebView cookies/storage.**
5. **No explicit WebView controller disposal or web-data clearing is coded in the feature.** Native widget/controller lifecycle behavior remains package/platform-owned.

### Potential risks / Not Verified

- External website authorization may be absent, misconfigured, or based on a persistent cookie. **Not Verified**.
- Website session may remain after app logout because the app does not clear WebView cookies. **Potential; persistence and impact Not Verified**.
- A redirect to another HTTP(S) host is allowed inside the WebView. Whether the external website redirects to untrusted origins is **Not Verified**.
- A long-hanging remote logout may delay local logout because no app-level timeout is specified in the default API client. Runtime conditions/custom Dio settings are **Not Verified**.
- Route/back-stack and native WebView destruction details require integration testing on Android and iOS.

## 6. Affected Files and Methods

| File | Relevant location | Responsibility |
|---|---|---|
| `lib/features/profile/presentation/view/profile_view.dart` | `ProfileView.build`, logout tile and listener (`:71-78,155-173`) | Confirmation UI, calls Cubit, navigates to Login on `AuthLoggedOut`. |
| `lib/features/auth/presentation/manager/auth_cubit.dart` | `AuthCubit.logout`, `_clearSession` (`:139-161`) | Current remote-first ordering, error states, local cleanup. |
| `lib/features/auth/domain/usecases/logout_usecase.dart` | `call()` (`:3-8`) | Delegates logout to repository. |
| `lib/features/auth/domain/repo/auth_repo.dart` | `logout()` (`:4-14`) | Logout contract. |
| `lib/features/auth/data/repo/auth_repo_impl.dart` | `logout()` (`:44-53`) | Propagates remote failure. |
| `lib/features/auth/data/datasource/auth_remote_data_source.dart` | `logout()` (`:102-110`) | POST to logout endpoint. |
| `lib/core/network/api_service.dart` | Request interceptor and refresh coordination (`:125-270,433-455`) | Token attachment, 401 refresh/retry, session epoch coordination. |
| `lib/core/network/auth_session_manager.dart` | `clearSession()` (`:299-315`), token update guard | Clears session and rejects refresh updates for old epoch. |
| `lib/core/network/tocken_storage_service.dart` | `clearTokens()` (`:258-269`) | Secure access/refresh token and expiry cleanup. |
| `lib/features/home/presentation/view/home_view.dart` | Website button (`:109-127`) | Pushes named WebView route. |
| `lib/core/navigation/app_routes.dart` | Legacy path/name (`:18-19`) | Route constants. |
| `lib/core/navigation/app_routing.dart` | `evaluateRedirect` (`:106-148`), route builder (`:399-407`) | Auth policy and route-scoped Cubit/view. |
| `lib/features/legacy_website/presentation/manager/legacy_website_cubit.dart` | Controller configuration/load/back/error (`:9-123`) | WebView lifecycle callbacks, scheme filter, page state. |
| `lib/features/legacy_website/presentation/manager/legacy_website_state.dart` | State model (`:1-30`) | Loading/progress/failure state. |
| `lib/features/legacy_website/presentation/view/legacy_website_view.dart` | `build`, `_handleBack` (`:16-115`) | WebView widget, loading/error/retry and back UI. |

## 7. Proposed Minimal Fixes

### Logout

1. Keep remote revocation as a best-effort call, but ensure local `AuthSessionManager.clearSession()` runs whether remote logout succeeds or throws.
2. Emit `AuthLoggedOut` and navigate to Login after local session invalidation, even if the remote endpoint is offline. If desired, preserve a non-blocking message that server-side revocation could not be confirmed; do not leave the local account active because revocation failed.
3. Preserve the current session epoch behavior. Clear local state exactly once and avoid retrying with a refresh token after local logout starts.
4. Consider an explicit bounded timeout for the best-effort remote request so a network that stalls cannot indefinitely delay local logout. Pick a duration based on product/network requirements; this audit cannot set it.
5. Keep secure-storage and preferences cleanup failure handling observable. `clearSession()` updates in-memory auth state before awaiting storage, but awaited preferences operations can throw before listener notification; tests should cover this edge case if the app promises local logout under storage errors.

The smallest likely code change is in `AuthCubit.logout()` plus focused Cubit tests; repository/data source can continue to return remote failures. An alternative is to make repository logout absorb remote failure, but that hides the distinction and is less explicit than best-effort handling at the orchestration boundary.

### Legacy WebView

1. If the page must be available only to signed-in employees, add the route to the centralized protected route policy (or adopt equivalent route metadata) and test direct unauthenticated navigation. This only protects Flutter navigation.
2. Confirm whether navigation to arbitrary HTTP(S) hosts is intended. If only the company site is intended, use a documented host policy and decide how external links should open. Do not invent a domain allowlist without the site owner confirming allowed hosts and login redirects.
3. Confirm with the website owner whether app logout must invalidate the website session. Only then decide whether to invoke a website logout endpoint or clear cookies for the relevant domain; do not globally clear WebView cookies without understanding cross-feature effects.
4. Confirm that `unrestricted` JavaScript is required by the site and that server-side authorization protects the target page.

## 8. Backend/Website Questions

- Does `/auth/logout` revoke the current access token, refresh token, both, or a server-side session? Is it idempotent?
- Is local logout expected to complete when the endpoint is unreachable? What user messaging is expected when remote revocation cannot be confirmed?
- What timeout should the app use for best-effort logout, and are custom Dio instances configured differently in production?
- Is `sup.serv5.net/admin/timesheets/timekeeping` protected by its own authentication and role checks on every request, including redirects and APIs called by the page?
- How does an employee authenticate to the website? Does it use a login screen, shared SSO, a one-time token, or an existing browser cookie?
- Which hostnames are expected for redirects, identity provider, static assets, and APIs? Should external links stay in the WebView or open externally?
- Should app logout revoke the website session? If yes, what website logout mechanism and cookie domain/storage scope should be used?
- Does the website's session persist across app restarts, and should it be shared with other embedded site features?
- Is JavaScript required, and does the website embed any non-HTTPS resources or custom URL schemes?

## 9. Risk Assessment

| Risk | Likelihood from code | Impact | Confidence |
|---|---|---|---|
| Offline logout leaves app credentials active | High when logout occurs offline/server unavailable | High on shared devices; user cannot sign out | Confirmed behavior |
| Unauthenticated deep link opens legacy WebView | Possible when route is invoked directly | Potential exposure of page shell; data impact depends on site auth | Route behavior confirmed; site impact Not Verified |
| WebView session persists after app logout | Unknown | Potential reuse of authenticated site session | Not Verified; no explicit cookie cleanup |
| Navigation to arbitrary HTTP(S) host remains embedded | Depends on page links/redirects | Potential phishing/content boundary concern | Policy confirmed; actual links Not Verified |
| In-flight token refresh restores session after successful logout | Low by implementation design | Would re-authenticate requests | Epoch guard is present; no such restore confirmed |

## 10. Test Plan

### Logout tests

1. Remote logout success: assert remote use case called once, secure access/refresh tokens and expiries are cleared, cached user/role/login/guest flags are cleared, manager becomes unauthenticated, Cubit emits `AuthLoggedOut`, and UI navigates to Login.
2. Remote logout returns server failure: assert local cleanup still occurs, Cubit reaches logged-out state, and Login navigation occurs; verify any best-effort failure notice does not retain the account session.
3. Remote logout throws a transport exception (offline): assert same local cleanup and navigation.
4. Slow/hanging request: with configured timeout, assert local logout finishes within the chosen bound and no stale credentials remain.
5. Concurrent refresh: pause a refresh response, perform logout, release refresh, and assert the session epoch prevents token persistence or authenticated state restoration.
6. A protected request started before logout receives 401 after logout: verify it cannot refresh/retry with cleared credentials.
7. Storage cleanup failure: inject preference/secure-storage failures and verify the defined local in-memory behavior and user-visible result.
8. Double tap/duplicate confirmation: verify only one logout operation runs.

### WebView tests

1. Home button pushes the named legacy route and starts the configured HTTPS URL.
2. Unauthenticated deep link: assert route is rejected/redirected if the route is classified as protected.
3. Navigation policy: allow confirmed company HTTPS hosts, handle confirmed external links as designed, reject non-HTTP(S) schemes, and test redirects across approved hosts.
4. Loading callbacks show progress; main-frame error displays failure and retry; subresource failures do not replace the whole page unless intended.
5. Back button navigates WebView history first and pops the Flutter route when there is no WebView history.
6. Pop route and verify widget/controller/platform view teardown without introducing an explicit cookie deletion side effect.
7. On Android and iOS, test site login, app logout, app restart, and WebView re-entry to document cookie/session behavior. Only add cookie clearing after confirming expected website logout semantics.
8. Verify website-side unauthenticated access and role restrictions with the website owner or a controlled test account; Flutter tests cannot prove this.

## 11. Exact Files Expected to Change

If approved for implementation, the minimal expected files are:

- `lib/features/auth/presentation/manager/auth_cubit.dart` — guarantee local session clearing and logged-out state after best-effort remote revocation.
- `test/features/auth/presentation/manager/auth_cubit_test.dart` — success, failure/offline, and refresh-race coverage.
- `lib/core/navigation/app_routing.dart` — only if product confirms the legacy website route must require an authenticated app session.
- `test/widget_test.dart` or a focused router test file — unauthenticated deep-link regression coverage, using existing widget test setup.
- `lib/features/legacy_website/presentation/manager/legacy_website_cubit.dart` — only if the website owner confirms host navigation policy, required JavaScript, or session teardown behavior.
- A focused legacy WebView test file — if the WebView flow behavior is changed and can be tested with the existing plugin/test setup.

No API contract or cookie behavior change should be made until backend/website answers clarify the intended session coupling.

## 12. Confirmation

No source files were modified. The only created file is this requested report, `LOGOUT_WEBVIEW_IMPACT_ANALYSIS.md`. The audit did not investigate password recovery/reset or unrelated features. External website behavior, server-side authorization, and native WebView cookie persistence remain **Not Verified**.
