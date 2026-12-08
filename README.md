<div align="center">

# 🎬 CineLog — Cinema & TV Series Tracker

**A streaming-grade Flutter catalogue & personal watchlist app** (`cinelog/`) built for **Mobile Development (KBTU)** — inspired by *Netflix*, *Apple TV+*, and *Letterboxd*.

![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.13+-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![State](https://img.shields.io/badge/State-Provider-F5C518?style=for-the-badge&logoColor=black)
![API](https://img.shields.io/badge/API-TVMaze%20v1%20%2B%20MockAPI-E50914?style=for-the-badge)
![Tests](https://img.shields.io/badge/Tests-28%20Offline%20Passing-2ECC71?style=for-the-badge)

</div>

---

## ✨ Highlights

- **Dark Cinema Noir Aesthetic** — Obsidian canvas (`#0E0E12`), elevated slate surfaces (`#1A1A22`), Cinema Gold (`#F5C518`) primary accent, `Poppins` + `Inter` typography via `google_fonts`, shimmer skeleton loading, `Hero` poster transitions, and tactile card press animations.
- **10 Complete Screens** — Full user journey from Onboarding & Auth Gate to auto-sliding Hero Carousel, debounced Search & Catalog, Parallax Show Details, clickable **Live Cast & Actor Filmography**, Swipe-to-Delete Watchlist CRUD, Settings, and About.
- **Live Streaming Data + Offline Resilience** — Powered by **TVMaze API v1** (browse, search, show details, live cast, actor credits) with durable offline JSON caching (`FileCacheStore` + `StaleBanner`) and deterministic `USE_FAKES=true` offline defence mode.
- **Adaptive Cross-Platform UI** — Blurred floating glass bottom dock (`BackdropFilter`) on mobile (`< 760px`), sleek dark `NavigationRail` on tablet/desktop (`>= 760px`), responsive 2–7 column poster grids, and `2.0x` system font-scale overflow protection.
- **Production-Grade Engineering** — Feature-first clean architecture, sealed `ApiException` hierarchy with exhaustive mapping, secure token storage (`flutter_secure_storage`), automatic `401` session redirect, `flutter analyze` **0 issues**, and **28 offline unit & widget tests**.

---

## 📱 Screens Overview (10)

| # | Screen | Key Capabilities |
|---|---|---|
| 1 | **Onboarding** | Cinema Noir poster fan showcase, persisted first-launch flag |
| 2 | **Login** | Adaptive split-screen layout (`>= 760px`), form validation, secure token persistence |
| 3 | **Home** | Auto-sliding ambient `HeroCarousel`, scroll-reactive AppBar, horizontal *Trending Now*, *Top Rated*, and *Sci-Fi & Thrillers* rows |
| 4 | **Discover (Catalog)** | 400ms debounced search, `GenreChip` filters, responsive 2–7 column poster grid, pagination, `StaleBanner` |
| 5 | **Show Details** | Parallax `SliverAppBar`, overlapping `Hero` poster, expandable storyline, live **Top Cast** portraits, sticky CTA |
| 6 | **Actor Profile** | Actor portrait, country/birth year badges, external TVMaze profile link, clickable **Filmography** poster grid |
| 7 | **My Watchlist** | 2:3 poster grid with progress bar & quick `+1 ep` auto-complete pill, status filters, swipe/long-press delete |
| 8 | **Log / Edit Form** | Validated Create/Edit form (`watched <= total`), 0–10 rating slider, `showDatePicker`, `PopScope` unsaved-changes guard |
| 9 | **Settings** | Dark/Light mode persistence, default watchlist filter, local avatar picker (`image_picker` + `permission_handler`) |
| 10 | **About** | App version (`package_info_plus`), build mode, environment hosts, open-source licences |

---

## 🏗️ Architecture

```mermaid
flowchart TB
  subgraph UI["Presentation Layer (lib/theme · lib/widgets · features/*/ui)"]
    Theme["AppColors · AppTextStyles (Poppins + Inter) · AppTheme"]
    Widgets["HeroCarousel · MovieRow · MovieCard · CastAvatarCard · FloatingNavBar"]
    Screens["10 Screens (Auth · Home · Discover · Details · Actor · Watchlist · Settings)"]
  end

  subgraph State["State Layer (Provider ChangeNotifiers)"]
    AuthN["AuthNotifier"]
    CatN["CatalogueNotifier (debounce · pagination · cast · credits)"]
    WatchN["WatchlistNotifier (CRUD · filter · +1 ep · 401 hook)"]
    SetN["SettingsNotifier"]
  end

  subgraph Data["Data Layer (Interface-Backed Repositories)"]
    ShowR["ShowRepository → HttpShowRepository (TVMaze) / FakeShowRepository"]
    WatchR["WatchlistRepository → HttpWatchlistRepository (MockAPI) / FakeWatchlistRepository"]
    AuthR["AuthRepository → HttpAuthRepository / FakeAuthRepository"]
  end

  subgraph Core["Core Layer (lib/core/)"]
    Api["ApiClient (Uri.https · 10s timeout · Bearer · 6 sealed ApiExceptions)"]
    Store["FlutterSecureStore · PrefsStore · FileCacheStore / InMemoryCacheStore"]
  end

  UI --> State --> Data --> Core
```

### Folder Structure (`cinelog/lib/`)
```text
cinelog/lib/
├── main.dart                     # Composition root (Fake vs Http wiring)
├── theme/                        # AppColors, AppTextStyles, AppTheme (Material 3)
├── widgets/                      # Reusable streaming UI (MovieCard, MovieRow, HeroCarousel, etc.)
├── core/
│   ├── env.dart                  # Single compile-time --dart-define source
│   ├── api/                      # ApiClient, sealed ApiException, ApiErrorMapper
│   ├── storage/                  # SecureStore, PrefsStore, FileCacheStore, InMemoryCacheStore
│   └── widgets/                  # CineLogApp, HomeShell, AsyncStateView, StaleBanner
└── features/
    ├── auth/                     # Onboarding & Login + AuthNotifier
    ├── catalogue/                # Home, Discover, ShowDetail, ActorDetail + TVMaze repo
    ├── watchlist/                # My Watchlist CRUD, Form, EnrichedWatchItem join
    └── settings/                 # Settings, Avatar picker + permissions, About
```

---

## 🌐 APIs Used

| Service | Purpose | Endpoints |
|---|---|---|
| **TVMaze API v1** (`api.tvmaze.com`) | Free public cinema/TV catalogue (no API key) | `GET /shows?page={n}` · `GET /search/shows?q={q}` · `GET /shows/{id}` · `GET /shows/{id}/cast` · `GET /people/{id}/castcredits?embed=show` |
| **MockAPI.io** (`env/prod.json`) | Personal HTTPS CRUD watchlist | `GET` / `POST` / `PUT` / `DELETE /api/v1/watchItems` |

---

## 🚀 Quick Start

```bash
cd cinelog
flutter pub get

# 1. Offline demo / defence mode (zero network needed)
flutter run --dart-define=USE_FAKES=true

# 2. Live TVMaze API on Chrome Web
flutter run -d chrome --dart-define-from-file=env/prod.json

# 3. Live HTTPS mode on Android / iOS
flutter run --dart-define-from-file=env/prod.json
```

### Quality Checks & Tests
```bash
cd cinelog
dart format --output=none --set-exit-if-changed .
flutter analyze          # 0 issues
flutter test             # 28 offline unit & widget tests
```

---

## 📚 Project Documentation
- **Proposal:** [`cinelog/PROPOSAL.md`](cinelog/PROPOSAL.md)
- **Architecture Decisions (ADR):** [`cinelog/docs/decisions.md`](cinelog/docs/decisions.md)
- **Requirements Traceability (`R1–R45`, `F1–F18`):** [`cinelog/docs/trace.md`](cinelog/docs/trace.md)
- **Third-Party Packages:** [`cinelog/docs/packages.md`](cinelog/docs/packages.md)
- **Changelog & Team:** [`cinelog/CHANGELOG.md`](cinelog/CHANGELOG.md) · [`cinelog/TEAM.md`](cinelog/TEAM.md)

---

## 📂 All Course Projects in This Repository

| Folder | Description |
|---|---|
| **[`cinelog/`](cinelog/)** | **Final Project (Flagship)** — CineLog streaming cinema & TV watchlist app (TVMaze API, live cast & actor filmography, CRUD, offline cache, 28 tests) |
| [`users_api/`](users_api/) | REST API client (Practices 11–15): persistence, secure storage, offline cache, permissions & signed release |
| [`shop/`](shop/) | State management with `Provider` |
| [`students_async/`](students_async/) | Asynchronous Dart & Flutter |
| [`reading_list/`](reading_list/) · [`signup_form/`](signup_form/) | Lists, forms & validation |
| [`practice_2/`](practice_2/) – [`practice_4/`](practice_4/) | Core Flutter layouts & widgets |

---

## 👤 Author

| Area | Owner | Institution |
|---|---|---|
| Architecture, UI/UX, Networking, Storage, Tests & Release | **Tolegen Alibi** (`Alibi0008`) | KBTU — Mobile Development |
