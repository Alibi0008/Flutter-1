# Architecture Decisions (ADR)

1. **TVMaze API v1 for Public Catalogue**: Zero API-key requirement, reliable HTTPS JSON, CORS-enabled for Chrome Web preview, rich posters, ratings, genres, and summaries.
2. **Cinema Noir Design System**: Obsidian dark default (`#0A0B0F` / `#14161F` / `#E5A93B` gold) with full light-mode parity and overflow-safe multi-column `Row` grids.
3. **Platform-Aware CacheStore**: `FileCacheStore` (`getApplicationDocumentsDirectory()`) on mobile for durable offline fallback; `InMemoryCacheStore` on Web (`kIsWeb`) and `USE_FAKES=true`.
4. **Strict Layer Boundaries**: `package:http` restricted to `lib/core/api/*`; `fromEnvironment` restricted to `lib/core/env.dart`; all repositories abstracted behind interfaces with deterministic `Fake*` implementations.
