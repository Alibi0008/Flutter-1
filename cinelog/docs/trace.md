# Requirements Traceability Matrix (`R1–R45`, `F1–F18`)

| Area | Implementation |
| --- | --- |
| Environment (`R36–R37`, `F5`) | `lib/core/env.dart`, `env/prod.json` |
| Networking & Errors (`R5–R6`, `R9–R11`, `F10`) | `lib/core/api/api_client.dart`, `api_exception.dart`, `api_error_mapper.dart` |
| Models & Join (`R12–R14`) | `ShowItem`, `WatchItem`, `EnrichedWatchItem.join` |
| State & Select (`R17–R18`) | `AuthNotifier`, `CatalogueNotifier`, `WatchlistNotifier`, `SettingsNotifier`, `WatchlistCountBadge` |
| Offline Cache (`R30`, `F9`) | `FileCacheStore`, `HttpShowRepository`, `StaleBanner` |
| Auth & 401 (`R27–R29`, `F2–F3`) | `FlutterSecureStore`, `CineLogApp` `GlobalKey<NavigatorState>`, `WatchlistNotifier.onUnauthorized` |
| Adaptive & Font Scale (`R34`) | `HomeShell`, `LoginScreen`, `CatalogueListScreen`, `WatchlistListScreen`, `WatchItemFormScreen` |
| Permissions & Storage (`R31–R32`) | `SettingsScreen` (`Permission.photos`, `openAppSettings()`, `getApplicationDocumentsDirectory()`) |
| About & Release (`R39`, `F16`) | `AboutScreen`, `android/app/build.gradle.kts` (`kz.kbtu.cinelog`) |
| Offline Tests (`R40–R42`, `F11`) | 25 tests in `test/` mirroring `lib/` |
