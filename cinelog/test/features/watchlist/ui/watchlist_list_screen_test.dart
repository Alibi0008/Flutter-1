import 'package:cinelog/core/api/api_exception.dart';
import 'package:cinelog/features/watchlist/data/fake_watchlist_repository.dart';
import 'package:cinelog/features/watchlist/state/watchlist_notifier.dart';
import 'package:cinelog/features/watchlist/ui/watchlist_list_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('shows offline error with Retry and recovers on tap', (
    tester,
  ) async {
    final repo = FakeWatchlistRepository(
      nextError: const NoConnectionException('offline'),
    );
    final notifier = WatchlistNotifier(repo);

    await tester.pumpWidget(
      ChangeNotifierProvider<WatchlistNotifier>.value(
        value: notifier,
        child: const MaterialApp(home: WatchlistListScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('You appear to be offline'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Breaking Bad'), findsOneWidget);
  });

  testWidgets('renders cleanly at 2.0x system font scale without overflow', (
    tester,
  ) async {
    final notifier = WatchlistNotifier(FakeWatchlistRepository());

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(2.0)),
        child: ChangeNotifierProvider<WatchlistNotifier>.value(
          value: notifier,
          child: const MaterialApp(home: WatchlistListScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Breaking Bad'), findsOneWidget);
  });
}
