# users_api

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Quality Checklist (Practice 13)

```text
$ flutter analyze
Analyzing users_api...
No issues found!

$ dart format .
Formatted 25 files (0 changed) in 0.37 seconds.

$ flutter test
00:01 +14: All tests passed!

$ bash tool/check_layers.sh
(no output — 0 violations)
```

## Environments & Run / Build Commands (Practice 14)

```bash
# 1. Default (local, jsonplaceholder.typicode.com)
flutter run

# 2. Offline demo mode (no network, FakeUserRepository)
flutter run --dart-define=USE_FAKES=true

# 3. Local environment file
flutter run --dart-define-from-file=env/local.json

# 4. Production release APK (signed, split-per-abi, obfuscated + symbols)
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols --dart-define-from-file=env/prod.json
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


