# Legacy Website Check-in Platform Channel Fix Finish Report

## Exact root cause

- The two channel errors are raised by `webview_flutter_android`'s generated Pigeon code when Dart talks to native handlers that are not registered on the active Flutter engine:
  - `PigeonInternalInstanceManager.clear` is called lazily by `PigeonInstanceManager._initInstance()` on first WebView use.
  - `WebStorage.instance` is called by `AndroidWebViewControllerCreationParams` when `WebViewController()` is constructed.
- Those native handlers are registered by `WebViewFlutterPlugin.onAttachedToEngine()` -> `ProxyApiRegistrar.setUp()` in `webview_flutter_android 4.14.1`.
- Current project registration is correct:
  - `android/app/src/main/kotlin/com/example/serv5_hub/MainActivity.kt` is a plain `FlutterActivity`, which registers plugins automatically.
  - `android/app/src/main/java/io/flutter/plugins/GeneratedPluginRegistrant.java` includes `io.flutter.plugins.webviewflutter.WebViewFlutterPlugin` at line `84`.
  - No custom `FlutterEngine`, `FlutterEngineCache`, or `configureFlutterEngine` override exists.
- Therefore the failing Android runtime was using stale native build state (an APK built before `webview_flutter_android` was added). Hot restart/reload can replace Dart code but cannot add native plugin registrations to an already installed APK.
- A full Android rebuild produced a running app where the WebView platform view was created normally and neither channel error occurred.

## Files changed

- `lib/features/legacy_website/presentation/manager/legacy_website_cubit.dart`

No attendance, check-in, API, repository, model, or business-logic files were changed.

## Fix applied

- Ensured the Android native plugin registration is present by rebuilding the Android app from the current `pubspec.yaml` / `GeneratedPluginRegistrant.java`; no manual `MainActivity` plugin registration was added because the standard `FlutterActivity` path already does it.
- Made WebView lifecycle handling safe in `LegacyWebsiteCubit`:
  - `load()`, `goBackIfPossible()`, and `_syncPageState()` check `isClosed` before and after asynchronous controller calls.
  - `onWebResourceError` checks `isClosed` before emitting.
  - Added narrow `on PlatformException` handling around WebView controller calls and mapped the message to the existing failure UI.
  - No broad `catch (e)` or exception hiding was introduced.
- The existing embedded WebView requirement and platform cookie storage behavior remain unchanged.

## Package versions

Resolved by `flutter pub deps --style=tree`:

- Flutter `3.47.7`, Dart `3.13.5`
- `webview_flutter 4.14.1`
- `webview_flutter_android 4.14.1`
- `webview_flutter_platform_interface 2.15.1`
- `webview_flutter_wkwebview 3.27.2`

No version mismatch was found.

## Build and test results

- `flutter pub deps --style=tree` — resolved the versions listed above.
- `flutter analyze` — `No issues found!`
- `flutter build apk --debug` — succeeded. Gradle emitted a non-fatal warning about `firebase_core` applying the Kotlin Gradle Plugin and some Kotlin daemon connection retries, but the APK built successfully.
- `flutter run -d emulator-5554 --debug --route=/legacy-website-checkin` — succeeded:
  - `WebViewFactory` loaded Android System WebView.
  - Platform view `0` was hosted using the SurfaceProducer backend.
  - No `PlatformException`, `channel-error`, `PigeonInternalInstanceManager`, or `WebStorage` errors appeared in the run log.
- Cold-started directly to `/legacy-website-checkin` twice after force-stopping the app; no channel errors appeared.
- Pressed Android back once from the WebView screen; no channel errors appeared.
- A UI dump after starting at `/home` showed the app redirects to login without a persisted session, so the Home button tap path was not independently exercised on the device during this fix verification.

## Remaining limitations

- Full login, redirect flow, actual legacy-site check-in submission, and cookie/session persistence after app restart were not verified on-device during this pass.
- In-app navigate-away-and-back through the Home button was not exercised on-device because the emulator session was unauthenticated and `/home` redirects to login.
- The error-producing run was not captured with logcat in this session; root cause was identified from the plugin source, the correct current native registration, and the successful full-rebuild runtime verification.
