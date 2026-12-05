import 'package:cinelog/core/api/api_exception.dart';
import 'package:cinelog/features/watchlist/data/fake_watchlist_repository.dart';
import 'package:cinelog/features/watchlist/models/watch_item.dart';
import 'package:cinelog/features/watchlist/models/watch_status.dart';
import 'package:cinelog/features/watchlist/state/watchlist_notifier.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('WatchlistNotifier', () {
    test('filters without mutating underlying list', () async {
      final notifier = WatchlistNotifier(FakeWatchlistRepository());
      addTearDown(notifier.dispose);

      await notifier.load();
      expect(notifier.totalCount, 4);

      notifier.setFilter(WatchStatus.watching.wireValue);
      expect(notifier.filteredItems.length, 1);
      expect(notifier.totalCount, 4);
    });

    test('blocks duplicate showId on addItem', () async {
      final notifier = WatchlistNotifier(FakeWatchlistRepository());
      addTearDown(notifier.dispose);
      await notifier.load();

      final duplicate = WatchItem(
        id: '',
        showId: 169,
        title: 'Breaking Bad',
        posterUrl: null,
        status: WatchStatus.watching,
        episodesWatched: 1,
        totalEpisodes: 62,
        userRating: 9,
        startedAt: DateTime.utc(2026, 3, 1),
        notes: '',
      );

      final ok = await notifier.addItem(duplicate);
      expect(ok, isFalse);
      expect(notifier.error, isA<ClientException>());
    });

    test(
      'incrementEpisode advances count and auto-completes at total',
      () async {
        final seed = <WatchItem>[
          WatchItem(
            id: '10',
            showId: 999,
            title: 'Mini Series',
            posterUrl: null,
            status: WatchStatus.watching,
            episodesWatched: 4,
            totalEpisodes: 5,
            userRating: 8,
            startedAt: DateTime.utc(2026, 1, 1),
            notes: '',
          ),
        ];
        final notifier = WatchlistNotifier(FakeWatchlistRepository(seed: seed));
        addTearDown(notifier.dispose);
        await notifier.load();

        final ok = await notifier.incrementEpisode('10');
        expect(ok, isTrue);
        expect(notifier.allItems.single.episodesWatched, 5);
        expect(notifier.allItems.single.status, WatchStatus.completed);
      },
    );

    test('triggers onUnauthorized callback on 401', () async {
      var unauthorizedCalled = false;
      final repo = FakeWatchlistRepository(
        nextError: const UnauthorizedException(),
      );
      final notifier = WatchlistNotifier(
        repo,
        onUnauthorized: () async {
          unauthorizedCalled = true;
        },
      );
      addTearDown(notifier.dispose);

      await notifier.load();
      expect(unauthorizedCalled, isTrue);
      expect(notifier.error, isA<UnauthorizedException>());
    });
  });
}
