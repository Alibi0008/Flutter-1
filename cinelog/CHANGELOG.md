# Changelog

## [1.0.0] - 2026-12-05
### Added
- Full **CineLog** cinema & TV series catalogue powered by **TVMaze API v1** with offline cache fallback and `StaleBanner`.
- Personal **Watchlist** CRUD (`MockAPI.io`) with KPI summary strip, status filter chips, quick `+1 ep` increment, duplicate protection, and `401` session expiry redirect.
- **Cinema Noir** dark/light theme system with adaptive `NavigationBar` / `NavigationRail` and responsive 2–5 column poster grid.
- Settings persistence (`SharedPreferences`), secure session token (`flutter_secure_storage`), local profile avatar (`image_picker` + `permission_handler`), and `AboutScreen`.
- 25 offline unit and widget tests covering networking, parsing, caching, state, and UI.
