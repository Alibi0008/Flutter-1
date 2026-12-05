import 'package:cinelog/core/api/api_exception.dart';
import 'package:cinelog/features/catalogue/models/show_item.dart';
import 'package:cinelog/features/watchlist/models/enriched_watch_item.dart';
import 'package:cinelog/features/watchlist/models/watch_item.dart';
import 'package:cinelog/features/watchlist/models/watch_status.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('WatchItem & EnrichedWatchItem', () {
    test('round-trips JSON and computes derived progressPercent', () {
      final original = WatchItem(
        id: '42',
        showId: 44933,
        title: 'Severance',
        posterUrl: 'https://example.com/p.jpg',
        status: WatchStatus.watching,
        episodesWatched: 5,
        totalEpisodes: 10,
        userRating: 9,
        startedAt: DateTime.utc(2026, 2, 1),
        notes: 'Great thriller',
      );

      final restored = WatchItem.fromJson(original.toJson());
      expect(restored.id, '42');
      expect(restored.showId, 44933);
      expect(restored.progressPercent, closeTo(0.5, 0.001));
      expect(restored.isCompleted, isFalse);
    });

    test('throws BadResponseException when title is missing', () {
      expect(
        () => WatchItem.fromJson(<String, dynamic>{'id': '1', 'showId': 10}),
        throwsA(
          isA<BadResponseException>().having((e) => e.field, 'field', 'title'),
        ),
      );
    });

    test('EnrichedWatchItem.join links WatchItem with ShowItem metadata', () {
      final watch = WatchItem(
        id: '1',
        showId: 169,
        title: 'Breaking Bad',
        posterUrl: null,
        status: WatchStatus.completed,
        episodesWatched: 62,
        totalEpisodes: 62,
        userRating: 10,
        startedAt: DateTime.utc(2026, 1, 1),
        notes: '',
      );
      const show = ShowItem(
        id: 169,
        name: 'Breaking Bad',
        summary: 'Drama',
        rating: 9.2,
        premiered: '2008-01-20',
        ended: '2013-09-29',
        runtime: 60,
        status: 'Ended',
        network: 'AMC',
        genres: <String>['Drama'],
        posterMedium: 'https://example.com/bb.jpg',
        posterOriginal: 'https://example.com/bb.jpg',
        officialSite: null,
        tvmazeUrl: 'https://www.tvmaze.com/shows/169',
      );

      final joined = EnrichedWatchItem.join(
        <WatchItem>[watch],
        <ShowItem>[show],
      );
      expect(joined.single.communityRating, '9.2');
      expect(joined.single.displayPoster, 'https://example.com/bb.jpg');
    });
  });
}
