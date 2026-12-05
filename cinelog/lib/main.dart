import 'package:cinelog/core/api/api_client.dart';
import 'package:cinelog/core/env.dart';
import 'package:cinelog/core/storage/cache_store.dart';
import 'package:cinelog/core/storage/file_cache_store.dart';
import 'package:cinelog/core/storage/flutter_secure_store.dart';
import 'package:cinelog/core/storage/in_memory_cache_store.dart';
import 'package:cinelog/core/storage/in_memory_secure_store.dart';
import 'package:cinelog/core/storage/prefs_store.dart';
import 'package:cinelog/core/storage/secure_store.dart';
import 'package:cinelog/core/widgets/cinelog_app.dart';
import 'package:cinelog/features/auth/data/auth_repository.dart';
import 'package:cinelog/features/auth/data/fake_auth_repository.dart';
import 'package:cinelog/features/auth/data/http_auth_repository.dart';
import 'package:cinelog/features/auth/state/auth_notifier.dart';
import 'package:cinelog/features/catalogue/data/fake_show_repository.dart';
import 'package:cinelog/features/catalogue/data/http_show_repository.dart';
import 'package:cinelog/features/catalogue/data/show_repository.dart';
import 'package:cinelog/features/catalogue/state/catalogue_notifier.dart';
import 'package:cinelog/features/settings/state/settings_notifier.dart';
import 'package:cinelog/features/watchlist/data/fake_watchlist_repository.dart';
import 'package:cinelog/features/watchlist/data/http_watchlist_repository.dart';
import 'package:cinelog/features/watchlist/data/watchlist_repository.dart';
import 'package:cinelog/features/watchlist/state/watchlist_notifier.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final prefsStore = PrefsStore(prefs);
  final useFakes = Env.useFakes;

  final SecureStore secureStore = useFakes
      ? InMemorySecureStore()
      : FlutterSecureStore();
  // FileCacheStore uses getApplicationDocumentsDirectory() on mobile; Web uses memory (R30).
  final CacheStore cacheStore = (useFakes || kIsWeb)
      ? InMemoryCacheStore()
      : const FileCacheStore();

  final catalogueClient = ApiClient(host: Env.catalogueHost);
  final watchlistClient = ApiClient(
    host: Env.watchlistHost,
    secureStore: secureStore,
  );

  final AuthRepository authRepo = useFakes
      ? FakeAuthRepository(secureStore)
      : HttpAuthRepository(secureStore);
  final ShowRepository showRepo = useFakes
      ? FakeShowRepository()
      : HttpShowRepository(client: catalogueClient, cacheStore: cacheStore);
  final useFakeWatchlist =
      useFakes || Env.watchlistHost.startsWith('67a000000000');
  final WatchlistRepository watchlistRepo = useFakeWatchlist
      ? FakeWatchlistRepository()
      : HttpWatchlistRepository(
          client: watchlistClient,
          basePath: Env.watchlistBasePath,
        );

  final authNotifier = AuthNotifier(authRepo, prefsStore);
  await authNotifier.restoreSession();

  final settingsNotifier = SettingsNotifier(prefsStore);
  final catalogueNotifier = CatalogueNotifier(showRepo);
  final watchlistNotifier = WatchlistNotifier(
    watchlistRepo,
    onUnauthorized: authNotifier.handleUnauthorized,
    initialFilter: settingsNotifier.defaultFilter,
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthNotifier>.value(value: authNotifier),
        ChangeNotifierProvider<SettingsNotifier>.value(value: settingsNotifier),
        ChangeNotifierProvider<CatalogueNotifier>.value(
          value: catalogueNotifier,
        ),
        ChangeNotifierProvider<WatchlistNotifier>.value(
          value: watchlistNotifier,
        ),
      ],
      child: const CineLogApp(),
    ),
  );
}
