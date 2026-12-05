import 'package:cinelog/core/storage/in_memory_secure_store.dart';
import 'package:cinelog/core/storage/prefs_store.dart';
import 'package:cinelog/features/auth/data/fake_auth_repository.dart';
import 'package:cinelog/features/auth/state/auth_notifier.dart';
import 'package:cinelog/features/settings/state/settings_notifier.dart';
import 'package:cinelog/features/settings/ui/settings_screen.dart';
import 'package:cinelog/features/watchlist/data/fake_watchlist_repository.dart';
import 'package:cinelog/features/watchlist/state/watchlist_notifier.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('toggling Cinema Noir Dark Mode persists to SharedPreferences', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final sharedPrefs = await SharedPreferences.getInstance();
    final prefsStore = PrefsStore(sharedPrefs);
    final settings = SettingsNotifier(prefsStore);
    final auth = AuthNotifier(
      FakeAuthRepository(InMemorySecureStore()),
      prefsStore,
      initialAuthenticated: true,
    );
    final watchlist = WatchlistNotifier(FakeWatchlistRepository());

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<SettingsNotifier>.value(value: settings),
          ChangeNotifierProvider<AuthNotifier>.value(value: auth),
          ChangeNotifierProvider<WatchlistNotifier>.value(value: watchlist),
        ],
        child: const MaterialApp(home: SettingsScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(settings.isDarkMode, isTrue);
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    expect(settings.isDarkMode, isFalse);
    expect(PrefsStore(sharedPrefs).isDarkMode, isFalse);
  });
}
