# CineLog

**CineLog** is a Flutter cinema & TV series catalogue and personal watchlist tracker built for the Mobile Development Final Project (covering Lab 2 `R1–R45` and Final Project `F1–F18`).

## Features
- **Onboarding & Auth Gate**: Cinema Noir onboarding showcase, adaptive split-screen login, persistent session token in `flutter_secure_storage`, automatic `401` redirect to Login.
- **Discover (TVMaze API v1)**: Paginated browse, 400ms debounced search, genre quick-filters, Spotlight hero banner, responsive 2–5 column poster grid, detail screen with external TVMaze link, and durable offline cache with `StaleBanner`.
- **My Watchlist (MockAPI.io CRUD)**: Full Create / Read / Update / Delete, KPI stats strip, status filters, quick `+1 ep` increment with auto-complete, duplicate guard, validated form with `showDatePicker` and `PopScope` unsaved-changes guard.
- **Settings & About**: Cinema Noir Dark/Light mode persistence (`SharedPreferences`), default watchlist filter, local profile avatar (`image_picker` + `permission_handler` + `getApplicationDocumentsDirectory()`), and `AboutScreen` (`package_info_plus`, environment & build mode).

## Run Locally

```bash
# 1. Install dependencies
flutter pub get

# 2. Offline defence mode (deterministic fakes, no network needed)
flutter run --dart-define=USE_FAKES=true

# 3. Chrome Web preview (offline fakes)
flutter run -d chrome --dart-define=USE_FAKES=true

# 4. Live HTTPS mode (TVMaze + MockAPI.io)
flutter run --dart-define-from-file=env/prod.json
```

## Verification

```bash
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
```
