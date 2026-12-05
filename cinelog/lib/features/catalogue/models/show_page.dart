import 'package:cinelog/features/catalogue/models/show_item.dart';

/// Paginated slice of shows returned by [ShowRepository] (R22, R30).
class ShowPage {
  const ShowPage({
    required this.items,
    required this.page,
    required this.hasNextPage,
    this.isFromCache = false,
    this.cachedAt,
  });

  final List<ShowItem> items;
  final int page;
  final bool hasNextPage;
  final bool isFromCache;
  final DateTime? cachedAt;
}
