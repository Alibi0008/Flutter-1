import 'package:cinelog/features/catalogue/models/show_item.dart';
import 'package:cinelog/features/watchlist/models/watch_item.dart';

/// Model-layer join combining personal [WatchItem] with live [ShowItem] metadata (R14).
class EnrichedWatchItem {
  const EnrichedWatchItem({required this.watchItem, this.show});

  final WatchItem watchItem;
  final ShowItem? show;

  String get displayTitle => show?.name ?? watchItem.title;
  String? get displayPoster => show?.posterMedium ?? watchItem.posterUrl;
  String get communityRating => show?.ratingLabel ?? 'NR';

  static List<EnrichedWatchItem> join(
    List<WatchItem> items,
    List<ShowItem> shows,
  ) {
    final byId = <int, ShowItem>{for (final s in shows) s.id: s};
    return items
        .map(
          (item) => EnrichedWatchItem(watchItem: item, show: byId[item.showId]),
        )
        .toList(growable: false);
  }
}
