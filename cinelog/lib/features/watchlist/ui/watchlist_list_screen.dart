import 'package:cinelog/core/widgets/async_state_view.dart';
import 'package:cinelog/features/watchlist/models/watch_item.dart';
import 'package:cinelog/features/watchlist/models/watch_status.dart';
import 'package:cinelog/features/watchlist/state/watchlist_notifier.dart';
import 'package:cinelog/features/watchlist/ui/watch_item_form_screen.dart';
import 'package:cinelog/theme/app_colors.dart';
import 'package:cinelog/widgets/genre_chip.dart';
import 'package:cinelog/widgets/movie_card.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Watchlist / Saved screen with compact responsive poster grid, swipe/long-press removal, and +1 ep.
class WatchlistListScreen extends StatefulWidget {
  const WatchlistListScreen({super.key});

  @override
  State<WatchlistListScreen> createState() => _WatchlistListScreenState();
}

class _WatchlistListScreenState extends State<WatchlistListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      final notifier = context.read<WatchlistNotifier>();
      if (notifier.allItems.isEmpty && !notifier.isLoading) {
        notifier.load();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<WatchlistNotifier>();
    final items = notifier.filteredItems;
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Watchlist'),
        actions: [
          IconButton(
            onPressed: () => _openForm(context),
            tooltip: 'Log title',
            icon: const Icon(Icons.add_circle_outline_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1360),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildFilterChips(context, notifier),
                Expanded(
                  child: AsyncStateView(
                    isLoading: notifier.isLoading,
                    error: notifier.error,
                    isEmpty: items.isEmpty,
                    emptyTitle: 'Your watchlist is empty',
                    emptyMessage: 'Save movies and series to track episodes. Swipe or long-press any poster to remove.',
                    emptyActionLabel: 'Log a title',
                    onEmptyAction: () => _openForm(context),
                    onRetry: () => context.read<WatchlistNotifier>().load(),
                    child: _buildPosterGrid(context, items),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChips(BuildContext context, WatchlistNotifier notifier) {
    final chipBarHeight = 28 + MediaQuery.textScalerOf(context).scale(16);
    final options = <(String, String)>[
      ('all', 'All (${notifier.totalCount})'),
      for (final s in WatchStatus.values) (s.wireValue, s.label),
    ];
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 12),
      child: SizedBox(
        height: chipBarHeight,
        child: ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          scrollDirection: Axis.horizontal,
          itemCount: options.length,
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (context, index) {
            final (wire, label) = options[index];
            return GenreChip(
              label: label,
              isSelected: notifier.filter == wire,
              onTap: () => context.read<WatchlistNotifier>().setFilter(wire),
            );
          },
        ),
      ),
    );
  }

  Widget _buildPosterGrid(BuildContext context, List<WatchItem> items) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = _columnsForWidth(constraints.maxWidth);
        final rows = (items.length / columns).ceil();
        return RefreshIndicator(
          color: AppColors.accent,
          onRefresh: () => context.read<WatchlistNotifier>().load(),
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 104),
            itemCount: rows,
            separatorBuilder: (_, _) => const SizedBox(height: 18),
            itemBuilder: (context, rowIndex) {
              final start = rowIndex * columns;
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var c = 0; c < columns; c++) ...[
                    if (c > 0) const SizedBox(width: 14),
                    Expanded(
                      child: start + c < items.length
                          ? _buildDismissibleCard(context, items[start + c])
                          : const SizedBox.shrink(),
                    ),
                  ],
                ],
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildDismissibleCard(BuildContext context, WatchItem item) {
    final ratingText = item.userRating > 0 ? '${item.userRating}/10' : 'NR';
    final epSubtitle = item.totalEpisodes > 0
        ? '${item.episodesWatched}/${item.totalEpisodes} ep · ${item.status.label}'
        : '${item.episodesWatched} ep · ${item.status.label}';

    return Dismissible(
      key: ValueKey<String>('watch_${item.id}'),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) => _askRemoveConfirmation(context, item),
      onDismissed: (_) => context.read<WatchlistNotifier>().deleteItem(item.id),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16),
        decoration: BoxDecoration(
          color: AppColors.cinemaRedMuted,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(
          Icons.delete_outline_rounded,
          color: AppColors.cinemaRed,
        ),
      ),
      child: MovieCard(
        heroTag: 'watch_${item.id}',
        title: item.title,
        subtitle: epSubtitle,
        posterUrl: item.posterUrl,
        ratingLabel: ratingText,
        onTap: () => _openForm(context, existing: item),
        onLongPress: () => _confirmAndRemove(context, item),
        bottomOverlay: _buildProgressOverlay(context, item),
      ),
    );
  }

  Widget _buildProgressOverlay(BuildContext context, WatchItem item) {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 16, 8, 8),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[AppColors.transparent, AppColors.badgeScrim],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!item.isCompleted)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: InkWell(
                onTap: () =>
                    context.read<WatchlistNotifier>().incrementEpisode(item.id),
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.accent,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    '+1 ep',
                    style: Theme.of(context).textTheme.labelSmall
                        ?.copyWith(color: AppColors.accentForeground),
                  ),
                ),
              ),
            ),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: item.progressPercent,
              minHeight: 4,
              color: item.status.color,
              backgroundColor: AppColors.glassBorder,
            ),
          ),
        ],
      ),
    );
  }

  int _columnsForWidth(double width) {
    if (width >= 1220) {
      return 7;
    }
    if (width >= 1020) {
      return 6;
    }
    if (width >= 820) {
      return 5;
    }
    if (width >= 600) {
      return 4;
    }
    if (width >= 400) {
      return 3;
    }
    return 2;
  }

  void _openForm(BuildContext context, {WatchItem? existing}) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => WatchItemFormScreen(existingItem: existing),
      ),
    );
  }

  Future<bool?> _askRemoveConfirmation(BuildContext context, WatchItem item) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remove title?'),
        content: Text('Remove "${item.title}" from your watchlist?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmAndRemove(BuildContext context, WatchItem item) async {
    final confirmed = await _askRemoveConfirmation(context, item);
    if (confirmed == true && context.mounted) {
      await context.read<WatchlistNotifier>().deleteItem(item.id);
    }
  }
}
