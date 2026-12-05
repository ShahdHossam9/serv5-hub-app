# Legacy Website Check-in Finish Report

## What changed

- Added embedded WebView entry point for `https://sup.serv5.net/admin/timesheets/timekeeping` using `webview_flutter: ^4.14.1`.
- Added a presentation-only feature; no `data/` or `domain/` layers were created.
- Existing App Check-in card, button, Cubit, state, datasource, repository, models, and business logic were left unchanged.
- Added a full-width outlined `Website Check-in` button immediately below `AttendanceCard` in `lib/features/home/presentation/view/home_view.dart`.
- Added a top-level `GoRoute` outside `StatefulShellRoute` so the WebView screen owns its own back handling.
- Preserved the website session through platform WebView cookie storage; no Serv5 Hub credentials or tokens are injected.
- Kept HTTP/HTTPS navigation inside the same WebView and prevented non-HTTP(S) schemes.

## Files created

- `lib/features/legacy_website/presentation/manager/legacy_website_state.dart`
- `lib/features/legacy_website/presentation/manager/legacy_website_cubit.dart`
- `lib/features/legacy_website/presentation/view/legacy_website_view.dart`

## Files modified

- `pubspec.yaml` — added `webview_flutter: ^4.14.1`.
- `pubspec.lock` — locked:
  - `webview_flutter 4.14.1`
  - `webview_flutter_android 4.14.1`
  - `webview_flutter_platform_interface 2.15.1`
  - `webview_flutter_wkwebview 3.27.2`
- `macos/Flutter/GeneratedPluginRegistrant.swift` — auto-updated by `flutter pub get` with `import webview_flutter_wkwebview`.
- `lib/core/navigation/app_routes.dart` — added `legacyWebsiteCheckIn` and `legacyWebsiteCheckInName`.
- `lib/core/navigation/app_routing.dart` — added top-level `GoRoute` with route-level `BlocProvider<LegacyWebsiteCubit>` and `LegacyWebsiteView`.
- `lib/core/di/service_locator.dart` — added guarded `ensureLegacyWebsiteDependencies()` using `getIt.isRegistered` / `registerFactory`.
- `lib/main.dart` — calls `ensureLegacyWebsiteDependencies()` during bootstrap.
- `test/widget_test.dart` — calls `ensureLegacyWebsiteDependencies()` in the existing getIt setup block.
- `lib/features/home/presentation/view/home_view.dart` — added the outlined button; existing attendance widget subtree is unchanged.
- `assets/translations/en.json` — added `home.websiteCheckIn`, `legacyWebsite.title`, `legacyWebsite.loadFailed`.
- `assets/translations/ar.json` — added matching Arabic keys.

## `target="_blank"` investigation

- Android: `webview_flutter_android-4.14.1/lib/src/android_webview_controller.dart:148-149` enables JavaScript windows, and `android/src/main/java/io/flutter/plugins/webviewflutter/WebChromeClientProxyApi.java:243-295` handles new windows internally instead of launching an external browser.
- iOS: `webview_flutter_wkwebview-3.27.2/lib/src/webkit_webview_controller.dart:171-183` loads `target="_blank"` requests into the same WKWebView via `WKUIDelegate`.
- No JavaScript rewriting or extra custom-tab/external-browser plugin was added.

## Platform compatibility checks

- Flutter `3.47.7`, Dart `3.13.5`.
- Android: `android/app/src/main/AndroidManifest.xml:6` already has `INTERNET`; `android/app/build.gradle.kts` uses `flutter.minSdkVersion` / Java 17 / Gradle `9.3.1`, compatible with WebView Android SDK 24+.
- iOS: `IPHONEOS_DEPLOYMENT_TARGET = 15.0`, compatible with WebView iOS 13+; `ios/Runner/AppDelegate.swift` already registers Flutter plugins.

## Verification results

- `flutter pub get` — succeeded (`Got dependencies!`).
- JSON validation via `python3 -m json.tool assets/translations/en.json` and `assets/translations/ar.json` — both valid.
- `dart format` run only on touched Dart files.
- `flutter analyze` — `No issues found!`
- Focused regression command:
  - `flutter test test/features/attendance/presentation/manager/check_in_cubit_test.dart test/features/attendance/data/datasource/check_in_remote_data_source_test.dart test/features/attendance/data/models/check_in_request_model_test.dart test/features/attendance/data/models/check_in_response_model_test.dart test/features/home/presentation/manager/home_cubit_test.dart`
  - Result: `All tests passed!` (23 tests).
- Baseline widget recheck:
  - `flutter test test/widget_test.dart`
  - Result: fails at current `test/widget_test.dart:130` with `Bad state: No element` while looking for `Forgot password?`.
  - This is pre-existing and not introduced by this change: `git show HEAD:test/widget_test.dart` has the same assertion at HEAD line `129`, and `git show HEAD:lib/features/auth/presentation/view/login_view.dart` shows the `login.forgot` text commented out at HEAD lines `242-249`.
  - AGENTS.md documented this baseline as failing at line `224`; the actual current HEAD fails earlier at the forgot-password step.
- An initial parallel test invocation hit a Flutter startup lock / macOS native-asset lipo race; all reported results above are from sequential reruns.

## Not verified

- No device/simulator run was performed.
- Legacy website login, redirect flow, and actual check-in submission were not exercised.
- Cookie persistence after app restart was not empirically tested; it relies on platform WebView cookie storage.
- No claim is made that the legacy website itself works beyond the plugin/source-level behavior documented above.
