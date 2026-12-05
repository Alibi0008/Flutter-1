# CineLog — Project Proposal

- **Student:** Tolegen (`al_tolegen@kbtu.kz`)
- **Application ID:** `kz.kbtu.cinelog`
- **Problem:** Viewers track shows and films across fragmented notes and streaming apps without offline access or episode progress stats.
- **Solution:** **CineLog** combines a live public cinema/TV catalogue (**TVMaze API v1**) with a personal HTTPS CRUD watchlist (**MockAPI.io**) in an adaptive **Cinema Noir** Flutter app.

## Endpoints
1. **Public Read-Only Catalogue — TVMaze API v1 (`https://api.tvmaze.com`)**
   - `GET /shows?page={page}` — paginated catalogue
   - `GET /search/shows?q={query}` — live debounced search
   - `GET /shows/{id}` — show detail
2. **Personal CRUD Backend — MockAPI.io (`env/prod.json`)**
   - `GET /api/v1/watchItems`
   - `POST /api/v1/watchItems`
   - `PUT /api/v1/watchItems/{id}`
   - `DELETE /api/v1/watchItems/{id}`

## Screens (8)
1. `OnboardingScreen`
2. `LoginScreen`
3. `CatalogueListScreen` (Discover)
4. `ShowDetailScreen`
5. `WatchlistListScreen` (My Watchlist)
6. `WatchItemFormScreen` (Create / Edit)
7. `SettingsScreen`
8. `AboutScreen`
