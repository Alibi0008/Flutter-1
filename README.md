# Users — a Flutter REST Client (Mobile Development, KBTU)

A multi-screen Flutter REST API client (`users_api/`) built to survive restarts, offline mode, and denied device permissions — with feature-first architecture, 16 offline tests, and a signed Android release APK.

| ![list](users_api/docs/list.png) | ![offline](users_api/docs/offline.png) |
|---|---|

## Run it
```bash
cd users_api
flutter pub get
flutter run --dart-define=USE_FAKES=true        # no network needed (demo mode)
flutter run --dart-define-from-file=env/local.json
flutter run --dart-define-from-file=env/prod.json
```
Release APK (`arm64`): see **Releases** → `v1.0.1` (`app-arm64-v8a-release.apk`, 17.3 MB) — install on any Android phone.

## Architecture (five lines)
- `users_api/lib/features/<name>/` — screen, `ChangeNotifier`, repository, and `const` widgets per feature (`users`, `auth`, `settings`, `profile`)
- `users_api/lib/core/api/` — `ApiClient`: `Uri.https`, 10 s timeout, `Authorization: Bearer` header, sealed `ApiException`
- `UserRepository` behind an `abstract interface class` with `HttpUserRepository` and `FakeUserRepository` for tests and demo mode
- Storage: `shared_preferences` (dark mode, city filter, avatar path), `flutter_secure_storage` (token), `Documents/users.json` (offline cache)
- `flutter test`: **16 tests** — JSON models, `UsersModel`, `MockClient` HTTP/error mapping, `UsersScreen` widget test, and form validators

## Project Artifacts
- **CV (1-page PDF):** [`users_api/docs/cv.pdf`](users_api/docs/cv.pdf)
- **Interview Prep (20 Q&A + 3 stories):** [`users_api/INTERVIEW.md`](users_api/INTERVIEW.md)
- **Live-Coding Warm-Ups:** [`users_api/warmups/`](users_api/warmups/)
- **Engineering Notes & Checklist:** [`users_api/NOTES.md`](users_api/NOTES.md) · [`users_api/README.md`](users_api/README.md)

## Course Projects in This Repository
| Folder | Topic |
|---|---|
| [`users_api/`](users_api/) | Flagship app (Practices 11–15): REST API, persistence, secure storage, offline cache, permissions, architecture, tests & signed release |
| [`shop/`](shop/) | State management with `Provider` |
| [`students_async/`](students_async/) | Asynchronous Dart & Flutter |
| [`reading_list/`](reading_list/) · [`signup_form/`](signup_form/) | Lists, forms & validation |
| [`practice_2/`](practice_2/) – [`practice_4/`](practice_4/) | Core Flutter layouts & widgets |

## Team
| Area | Owner | Reviewer |
|---|---|---|
| Core API, Auth, Settings, Users, Profile, Release | Tolegen Alibi (`Alibi0008`) | Course instructor |
