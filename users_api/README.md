# Users — a Flutter REST client

A multi-screen Flutter client for browsing and creating users from a REST API, built to survive restarts, offline mode, and denied device permissions.

| ![list](docs/list.png) | ![offline](docs/offline.png) |
|---|---|

## Run it
```bash
flutter pub get
flutter run --dart-define=USE_FAKES=true        # no network needed (demo mode)
flutter run --dart-define-from-file=env/local.json
flutter run --dart-define-from-file=env/prod.json
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols --dart-define-from-file=env/prod.json
```
Release APK (`arm64`): see **Releases** → `v1.0.1` — install on any Android phone.

## Architecture (five lines)
- `lib/features/<name>/` — screen, `ChangeNotifier`, repository, and `const` widgets per feature (`users`, `auth`, `settings`, `profile`)
- `lib/core/api/` — `ApiClient`: `Uri.https`, 10 s timeout, `Authorization: Bearer` header, sealed `ApiException`
- `UserRepository` behind an `abstract interface class` with `HttpUserRepository` and `FakeUserRepository` for tests and demo mode
- Storage: `shared_preferences` (theme, city filter, avatar path), `flutter_secure_storage` (auth token), `Documents/users.json` (offline cache)
- `flutter test`: **16 tests** — JSON models, `UsersModel`, `MockClient` HTTP/error mapping, `UsersScreen` widget test, and form validators

## Team
| Area | Owner | Reviewer |
|---|---|---|
| Core API, Auth, Settings, Users, Profile, Release | Alibi (`Alibi0008`) | Course instructor |

## Quality Checklist (Practice 13)

```text
$ flutter analyze
Analyzing users_api...
No issues found!

$ dart format .
Formatted 27 files (0 changed)

$ flutter test
00:01 +16: All tests passed!

$ bash tool/check_layers.sh
(no output — 0 violations)
```

## Pre-Release Checklist (14 Boxes — Practice 14)

- [x] 1. Unique reverse-domain `applicationId` & `namespace` (`kz.thenbhd.users` in `android/app/build.gradle.kts`)
- [x] 2. Version bumped in `pubspec.yaml` (`1.0.1+2`) and read via `flutter.versionCode` / `flutter.versionName`
- [x] 3. `.gitignore` blocks `*.jks`, `*.keystore`, `android/key.properties`, `env/*.local.json`, `/releases/` (committed before key generation)
- [x] 4. Release build signed with personal upload key (`CN=Alibi, O=Thenbhd, C=KZ` verified via `apksigner`) and `isMinifyEnabled = true`
- [x] 5. Zero secrets in git history (`git log --all --diff-filter=A --name-only` contains no `.jks` or `key.properties`)
- [x] 6. Single compile-time config file `lib/core/env.dart` (only file calling `fromEnvironment`) + `env/local.json` & `env/prod.json`
- [x] 7. `AboutScreen` shows version, build number, build mode, `Env.name`, `Env.host`, and `showLicensePage`
- [x] 8. Developer API host switch gated strictly behind `if (kDebugMode)`
- [x] 9. Custom launcher icon (adaptive Android + no-alpha iOS) and native splash screen (Android 12 included)
- [x] 10. Human-readable app name `"Users"` in `AndroidManifest.xml` and `Info.plist`
- [x] 11. `android.permission.INTERNET` declared in main `AndroidManifest.xml`
- [x] 12. Obfuscated `app-arm64-v8a-release.apk` (17.3 MB) archived with `symbols/` in `releases/1.0.1+2/` + `.aab` built via `flutter build appbundle`
- [x] 13. Quality gates green: `flutter analyze` (0 issues), `dart format .` (0 diffs), `flutter test` (+14 passed), `tool/check_layers.sh` (0 violations)
- [ ] 14. Installed `app-arm64-v8a-release.apk` on a real phone over mobile data & published GitHub Release `v1.0.1` (`screenshot_about_release.png`, `screenshot_release_page.png` — pending manual screenshots)
