import 'package:cinelog/core/storage/in_memory_secure_store.dart';
import 'package:cinelog/core/storage/prefs_store.dart';
import 'package:cinelog/core/widgets/cinelog_app.dart';
import 'package:cinelog/features/auth/data/fake_auth_repository.dart';
import 'package:cinelog/features/auth/state/auth_notifier.dart';
import 'package:cinelog/features/catalogue/data/fake_show_repository.dart';
import 'package:cinelog/features/catalogue/state/catalogue_notifier.dart';
import 'package:cinelog/features/settings/state/settings_notifier.dart';
import 'package:cinelog/features/watchlist/data/fake_watchlist_repository.dart';
import 'package:cinelog/features/watchlist/state/watchlist_notifier.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Auth gate flows Onboarding -> Login -> HomeShell', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final prefs = PrefsStore(await SharedPreferences.getInstance());
    final auth = AuthNotifier(FakeAuthRepository(InMemorySecureStore()), prefs);
    final settings = SettingsNotifier(prefs);
    final catalogue = CatalogueNotifier(FakeShowRepository());
    final watchlist = WatchlistNotifier(FakeWatchlistRepository());

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthNotifier>.value(value: auth),
          ChangeNotifierProvider<SettingsNotifier>.value(value: settings),
          ChangeNotifierProvider<CatalogueNotifier>.value(value: catalogue),
          ChangeNotifierProvider<WatchlistNotifier>.value(value: watchlist),
        ],
        child: const CineLogApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Get Started'), findsOneWidget);
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    expect(find.text('Sign In'), findsOneWidget);
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();

    expect(find.text('Discover'), findsWidgets);
  });
}
