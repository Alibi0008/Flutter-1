<div align="center">

# 🎬 CineLog

**Personal Cinema & TV Series Catalogue and Watchlist Tracker** (`kz.kbtu.cinelog`)

![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=flat-square&logo=flutter)
![Dart](https://img.shields.io/badge/Dart-3.13+-0175C2?style=flat-square&logo=dart)
![Tests](https://img.shields.io/badge/Tests-28%20Passing-2ECC71?style=flat-square)
![API](https://img.shields.io/badge/API-TVMaze%20v1-F5C518?style=flat-square)

</div>

---

## Features
- **Onboarding & Auth Gate**: Cinema Noir poster showcase, adaptive split-screen login (`>= 760px`), persistent session token in `flutter_secure_storage`, and automatic `401` redirect to Login.
- **Home**: Auto-sliding ambient `HeroCarousel` with dot indicators, transparent-to-solid scroll AppBar, and horizontal streaming rows (*Trending Now*, *Top Rated*, *Sci-Fi & Thrillers*).
- **Discover (TVMaze API v1)**: Paginated browse, 400ms debounced search, `GenreChip` filters, responsive 2–7 column poster grid, shimmer skeletons, and durable offline cache with `StaleBanner`.
- **Show Details & Live Cast**: Parallax `SliverAppBar`, overlapping `Hero` poster, expandable storyline, live clickable **Top Cast** portraits (`GET /shows/{id}/cast`), and sticky primary CTA.
- **Actor Profile & Filmography**: Dedicated `ActorDetailScreen` showing portrait, bio badges, TVMaze profile link, and clickable filmography poster grid (`GET /people/{id}/castcredits?embed=show`).
- **My Watchlist (MockAPI.io CRUD)**: 2:3 poster grid with progress bar, quick `+1 ep` auto-complete pill, status filters, swipe-to-delete (`Dismissible`) & long-press removal, duplicate guard, validated Create/Edit form with `showDatePicker` and `PopScope` dirty guard.
- **Settings & About**: Dark/Light mode persistence (`SharedPreferences`), default filter, local avatar picker (`image_picker` + `permission_handler` + `getApplicationDocumentsDirectory()`), and `AboutScreen` (`package_info_plus`).

## Run Locally

```bash
flutter pub get

# Offline defence mode (deterministic fakes, no network needed)
flutter run --dart-define=USE_FAKES=true

# Live TVMaze API on Chrome Web
flutter run -d chrome --dart-define-from-file=env/prod.json

# Live HTTPS mode on Android / iOS
flutter run --dart-define-from-file=env/prod.json
```

## Verification

```bash
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
```
