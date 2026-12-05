import 'package:cinelog/features/watchlist/state/watchlist_notifier.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Navigation badge showing total saved watchlist items.
class WatchlistCountBadge extends StatelessWidget {
  const WatchlistCountBadge({super.key, required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    // context.select limits rebuilds to changes in totalCount only (R18).
    final count = context.select<WatchlistNotifier, int>((n) => n.totalCount);
    if (count == 0) {
      return Icon(icon);
    }
    return Badge.count(count: count, child: Icon(icon));
  }
}
