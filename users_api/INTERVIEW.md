# Interview Preparation (Practice 15)

## Twenty Junior Flutter Questions (Three Sentences Each)

*Format: (1) Definition · (2) Where it lives in this repo · (3) One level deeper. Items marked with `★` are priority rehearsal questions.*

1. **What is the difference between `StatelessWidget` and `StatefulWidget`?**  
   A `StatelessWidget` is immutable and rebuilds only when its inputs or inherited dependencies change, while a `StatefulWidget` owns a separate mutable `State` object that persists across rebuilds. In `lib/features/users/widgets/user_tile.dart`, `UserTile` is a `const StatelessWidget`, whereas `lib/features/auth/login_screen.dart` uses `StatefulWidget` to hold `TextEditingController`s and `_loading`. Because `Widget` instances are cheap configuration descriptions recreated on every build, keeping controllers in `State` prevents losing text input when the parent rebuilds.

2. **Why does `const` matter on widgets?**  
   Marking a widget constructor `const` lets Flutter canonicalize the instance at compile time and skip rebuilding that subtree when the parent rebuilds. In `lib/features/users/widgets/state_views.dart`, `LoadingView` and `GenericError` are `const` leaves used inside `UsersScreen`. Even when `UsersModel` notifies listeners, Flutter compares widget references with `identical()` and short-circuits work on unchanged `const` widgets.

3. **What is `BuildContext`?**  
   `BuildContext` is a widget's handle to its own `Element` in the element tree, used to look up inherited widgets like `Theme`, `Navigator`, and `Provider`. In `lib/features/users/users_screen.dart`, `context.watch<UsersModel>()` walks up the tree to find the nearest `ChangeNotifierProvider<UsersModel>`. Calling `Navigator.of(context)` or `ScaffoldMessenger.of(context)` after an `await` requires checking `mounted` first because the element may have been unmounted while the future was pending.

4. **Why must `TextEditingController` be created in `State` and disposed in `dispose()`?**  
   `TextEditingController` holds listeners and native text-input state, so creating it inside `build()` resets the field on every frame and leaks memory. In `lib/features/users/new_user_screen.dart`, `_name`, `_username`, and `_email` are fields on `_NewUserScreenState` and are all freed in `dispose()`. Failing to dispose controllers keeps their listener lists alive until the widget tree is garbage-collected, which can cause memory leaks on repeated screen navigation.

5. **What is the difference between `Future` and `Stream`?**  
   A `Future` represents a single asynchronous value or error that completes once, while a `Stream` delivers zero or more asynchronous events over time. In `lib/core/api/api_client.dart`, `getJson` returns a `Future<dynamic>` for a one-shot HTTP request. Streams require explicit subscription cancellation in `dispose()`, whereas a `Future` completes once and only needs a `mounted` check before calling `setState`.

6. **What does `WidgetsFlutterBinding.ensureInitialized()` do?**  
   It initializes the Flutter engine's platform-channel binding so plugins can communicate with native Android/iOS code before `runApp()` is called. In `lib/main.dart`, we call it on the very first line of `main()` before reading `SharedPreferencesAsync` and `SecureStore`. Reading `darkMode` before `runApp()` prevents a one-frame flash of the light theme on cold start.

7. **Why do we check `mounted` after an `await`?**  
   While an `async` function is suspended at an `await`, the user can navigate away and unmount the widget, invalidating its `State` and `BuildContext`. In `lib/features/profile/profile_screen.dart`, after `await ImagePicker().pickImage(...)` we check `if (!mounted) return;` before calling `setState` or showing a `SnackBar`. Without that check, Flutter throws a `setState() called after dispose()` error in debug mode and can crash on stale context lookups.

8. **What is `ChangeNotifier` and how does `notifyListeners()` work?**  
   `ChangeNotifier` is a lightweight observable class that notifies registered listeners whenever its state changes. In `lib/features/settings/settings_model.dart`, `setDark(bool v)` updates `_dark` and calls `notifyListeners()` *before* `await _prefs.setBool(...)` so the UI responds immediately without waiting for disk I/O. It lives in `package:flutter/foundation.dart`, which keeps our models free of `package:flutter/material.dart`.

9. **Why use `Provider` instead of passing callbacks down five levels?**  
   `Provider` uses `InheritedWidget` under the hood to expose state to any descendant in `O(1)` lookup time without threading constructor parameters through every intermediate widget. In `lib/main.dart`, `MultiProvider` registers `SettingsModel`, `AuthModel`, and `UsersModel` above `MaterialApp` so `UsersScreen`, `SettingsSheet`, and `AboutScreen` all read the same instances. It also manages the lifecycle automatically by calling `dispose()` on each `ChangeNotifier` when the provider leaves the tree.

10. **★ What is the difference between `context.watch`, `context.read`, and `context.select`?**  
    `context.watch<T>()` subscribes the widget to rebuild whenever `T` notifies, `context.read<T>()` fetches `T` once without subscribing, and `context.select<T, R>()` rebuilds only when a specific derived value `R` changes. In `lib/features/users/users_screen.dart`, `UsersScreen.build` uses `context.watch<UsersModel>()` to render state, while `UserList` uses `context.read<UsersModel>()` for the `RefreshIndicator.onRefresh` callback. Calling `watch` inside an `onPressed` callback throws a runtime assertion because event handlers are not part of the build phase.

11. **Why put a `Repository` between a `Model` and `ApiClient`?**  
    A repository abstracts *where* data comes from (network, local file cache, or an in-memory fake) and translates low-level failures into domain models and exceptions. In `lib/features/users/user_repository.dart`, `HttpUserRepository.getAll()` fetches from `ApiClient`, saves to `UsersCache`, and falls back to the cache on `NoConnectionException`. Because `UsersModel` only depends on `abstract interface class UserRepository`, tests can inject `FakeUserRepository` with zero network or disk access.

12. **What is a `sealed class` in Dart and why use it for `ApiException`?**  
    A `sealed class` restricts its direct subtypes to the same library, allowing the Dart compiler to verify that `switch` expressions are exhaustive without a `default` branch. In `lib/core/api/api_exception.dart`, `ApiException` is sealed with `NoConnectionException`, `ServerException`, `NotFoundException`, `UnauthorizedException`, and `BadResponseException`, and `UsersScreen` switches on all of them. If a new exception subtype is added later, the compiler immediately flags every `switch` that forgot to handle it.

13. **Why check the HTTP status code before decoding JSON?**  
    Error responses like `404` or `503` often return HTML or an empty body instead of the expected JSON shape, so decoding first produces a misleading `FormatException`. In `lib/core/api/api_client.dart`, `_check(r)` maps `401`, `404`, and `5xx` to typed `ApiException`s before `_decode(r)` ever runs. This guarantees that `User.fromJson` only receives `2xx` payloads and error screens show the true cause.

14. **★ Why can JSON parsing fail between `int` and `double` (or `String`) in Dart?**  
    `jsonDecode` returns `dynamic` values typed strictly by the JSON token (`1` is `int`, `1.0` is `double`, `"-37.3159"` is `String`), so an unchecked `as String` or `as double` cast throws `TypeError` when the server sends a different token type. In `lib/features/users/user.dart`, `Geo.fromJson` casts `json['lat'] as String` and parses it with `double.parse`, which we reproduced and tested in `test/features/users/user_test.dart`. Letting `fromJson` throw `TypeError` and catching it in `HttpUserRepository._parse` as `BadResponseException` surfaces broken API contracts instead of silently corrupting data.

15. **When do you use `shared_preferences`, `flutter_secure_storage`, and `path_provider` (`Documents` vs `Temporary`)?**  
    Use `shared_preferences` for small non-sensitive settings, `flutter_secure_storage` for secrets like auth tokens, and `getApplicationDocumentsDirectory()` for app data files that must survive OS cache cleanup. In this project, `SettingsModel` stores `darkMode`/`cityFilter` in `shared_preferences`, `lib/core/storage/secure_store.dart` stores the Bearer token in Keystore/Keychain, and `lib/features/users/users_cache.dart` writes `users.json` to `Documents`. Never store persistent data in `getTemporaryDirectory()`, because Android's "Clear cache" deletes it without warning.

16. **How should runtime permissions like camera access be handled?**  
    Declare the permission in `AndroidManifest.xml` and `Info.plist`, request it only at the moment the user taps the feature, and handle every `PermissionStatus` branch including `permanentlyDenied`. In `lib/features/profile/profile_screen.dart`, `_takePhoto()` calls `Permission.camera.request()` on tap, shows a `SnackBar` on `denied`, and opens an `AlertDialog` leading to `openAppSettings()` on `permanentlyDenied`. Also check `picked == null` after `ImagePicker().pickImage` so pressing Cancel never crashes with a `!` null-check error.

17. **What is the difference between a unit test and a widget test in Flutter?**  
    A unit test verifies pure Dart logic (models, repositories, validators) without building a UI tree, while a widget test (`testWidgets`) pumps widgets into an in-memory test harness to verify rendering and user interaction. In `test/features/users/user_repository_test.dart`, we unit-test `HttpUserRepository` with `MockClient`, whereas `test/features/users/users_screen_test.dart` uses `tester.pumpWidget` and `tester.tap(find.text('Retry'))`. Both run offline in about a second without an emulator, because `testWidgets` controls time via `FakeAsync`.

18. **Why extract a `StatelessWidget` instead of writing a `_buildHeader()` helper method?**  
    An extracted `StatelessWidget` can be `const`, gets its own `BuildContext` and rebuild boundary, and appears by name in Flutter DevTools, whereas a helper method runs inside the parent's `build()`. In `lib/features/users/widgets/user_tile.dart` and `offline_banner.dart`, `UserTile` and `OfflineBanner` are extracted `const` widgets keeping `UsersScreen.build()` under 60 lines. Helper methods also hide rebuild costs because any state change in the parent unconditionally re-executes every helper method.

19. **★ How do `--dart-define` and `String.fromEnvironment` work, and why can't they change at runtime?**  
    `String.fromEnvironment` reads compile-time constants passed via `--dart-define` or `--dart-define-from-file` and bakes them directly into the compiled binary. In `lib/core/env.dart`, `Env.host`, `Env.name`, and `Env.useFakes` are the only `fromEnvironment` calls in the entire app, fed by `env/local.json` or `env/prod.json`. Because the values are fixed at compile time, our runtime `Developer: API host` switch in `settings_screen.dart` uses `shared_preferences` and is gated behind `if (kDebugMode)` so it is tree-shaken out of release builds.

20. **★ What happens if you lose or leak your Android signing keystore, and what does `--obfuscate --split-debug-info` do?**  
    Android identifies app updates by matching `applicationId` and signing certificate, so losing the `.jks` blocks future updates and leaking it lets an attacker sign malicious updates for your users (unless Google Play App Signing holds the real key and you only rotate the upload key). In `android/app/build.gradle.kts`, our release build is signed with `C:\Users\toleg\upload-keystore.jks` via gitignored `android/key.properties`, and built with `--split-per-abi --obfuscate --split-debug-info=build/symbols`. Obfuscation shrinks and scrambles Dart symbols in the APK, so you must archive `build/symbols` alongside each release to decode crash traces later with `flutter symbolize`.

---

## Three One-Minute Stories

### 1. A Bug Story (Five Beats: Symptom · Wrong Guess · What Found It · Fix · Habit)
- **Symptom:** When running `flutter test`, 13 tests passed in under a second, but the last test (`users_screen_test.dart: shows the offline view and Retry`) hung forever until `Ctrl+C`.
- **Wrong first guess:** I initially suspected `await tester.pumpAndSettle()` was looping forever because `CircularProgressIndicator` has an infinite animation, so I replaced it with `await tester.pump(Duration(milliseconds: 60))` — yet the test still hung.
- **What actually found it:** Tracing line by line inside `testWidgets`, I noticed `await model.load()` ran *before* `pumpWidget`, while `FakeUserRepository` already had `delay: Duration(milliseconds: 50)`. Because `testWidgets` runs inside `FakeAsync`, `Future.delayed(50ms)` never advances unless `tester.pump()` is called — so `await model.load()` deadlocked on line 13.
- **The fix:** I initialized `FakeUserRepository(fail: true)` with `Duration.zero` for the initial `await model.load()`, set `repo.delay = Duration(milliseconds: 50)` only right before `tester.tap(find.text('Retry'))`, and finished with `await tester.pump(Duration(milliseconds: 60))`. All 14 tests immediately passed in 1 second.
- **The habit:** In widget tests, never `await` a delayed `Future` before `pumpWidget` — keep setup synchronous (`Duration.zero`) and only introduce fake delays when explicitly testing an in-flight loading state with `tester.pump(duration)`.

### 2. A Design Decision
- **Decision:** Put `UserRepository` behind an `abstract interface class` and pass `http.Client` into `ApiClient`'s constructor, instead of calling `http.get(...)` directly inside `UsersModel`.
- **The alternative and its cost:** Calling `http.get` inside `UsersModel` would have saved two files initially, but every test of `UsersModel` and `UsersScreen` would require live Wi-Fi, could break whenever `jsonplaceholder.typicode.com` is slow, and could never reliably test `404`, `500`, `SocketException`, or offline demo mode.
- **Payoff:** With constructor injection and `FakeUserRepository`, all 14 unit and widget tests run offline in ~1 second, and switching `USE_FAKES=true` gives an instant demo build for presentations with no internet.

### 3. One Thing I Would Do Differently
- I would design the `UserRepository` interface and `FakeUserRepository` **first** (before wiring the real REST API) and enable `tool/check_layers.sh` from day one.
- In our semester progression, `UsersScreen` and `SettingsSheet` were initially built together in one file and `main.dart` imported `package:http` directly, which required refactoring `ApiClient.live(...)` and splitting `_FilteredUsers` later so widget tests wouldn't fail on missing `SettingsModel` providers.
- Starting with the interface, fake, and layer script upfront makes every new screen testable the minute it is written.
