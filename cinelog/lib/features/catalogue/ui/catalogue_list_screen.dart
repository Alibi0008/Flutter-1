import 'package:cinelog/core/widgets/async_state_view.dart';
import 'package:cinelog/core/widgets/stale_banner.dart';
import 'package:cinelog/features/catalogue/models/show_item.dart';
import 'package:cinelog/features/catalogue/state/catalogue_notifier.dart';
import 'package:cinelog/features/catalogue/ui/show_detail_screen.dart';
import 'package:cinelog/theme/app_colors.dart';
import 'package:cinelog/widgets/genre_chip.dart';
import 'package:cinelog/widgets/movie_card.dart';
import 'package:cinelog/widgets/shimmer_placeholder.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Search & Catalog screen with compact Letterboxd-sized poster grid (~160px cards).
class CatalogueListScreen extends StatefulWidget {
  const CatalogueListScreen({super.key});

  @override
  State<CatalogueListScreen> createState() => _CatalogueListScreenState();
}

class _CatalogueListScreenState extends State<CatalogueListScreen> {
  static const List<String> _genres = <String>[
    'All',
    'Drama',
    'Sci-Fi',
    'Crime',
    'Thriller',
    'Comedy',
  ];

  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      final notifier = context.read<CatalogueNotifier>();
      if (notifier.items.isEmpty && !notifier.isLoading) {
        notifier.loadInitial();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<CatalogueNotifier>();
    final visible = notifier.visibleItems;
    return Scaffold(
      appBar: AppBar(title: const Text('Explore Catalog')),
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1360),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (notifier.isFromCache)
                  StaleBanner(
                    savedAt: notifier.cachedAt,
                    onRetry: () =>
                        context.read<CatalogueNotifier>().loadInitial(),
                  ),
                _buildSearchAndFilters(context, notifier),
                Expanded(
                  child: AsyncStateView(
                    isLoading: notifier.isLoading,
                    error: notifier.error,
                    isEmpty: visible.isEmpty,
                    emptyTitle: 'Nothing found',
                    emptyMessage: 'No movies or series matched your search. Try another title or genre.',
                    emptyActionLabel: 'Clear filters',
                    onEmptyAction: _resetFilters,
                    onRetry: () =>
                        context.read<CatalogueNotifier>().loadInitial(),
                    child: _buildResponsiveGrid(notifier, visible),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchAndFilters(
    BuildContext context,
    CatalogueNotifier notifier,
  ) {
    final chipBarHeight = 28 + MediaQuery.textScalerOf(context).scale(16);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: TextField(
              controller: _searchController,
              onChanged: (v) =>
                  context.read<CatalogueNotifier>().updateQuery(v),
              decoration: InputDecoration(
                hintText: 'Search movies, series, genres...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: notifier.query.isEmpty
                    ? null
                    : IconButton(
                        onPressed: _clearSearch,
                        icon: const Icon(Icons.close_rounded),
                      ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: chipBarHeight,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _genres.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final genre = _genres[index];
                return GenreChip(
                  label: genre,
                  isSelected: notifier.selectedGenre == genre,
                  onTap: () =>
                      context.read<CatalogueNotifier>().selectGenre(genre),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResponsiveGrid(
    CatalogueNotifier notifier,
    List<ShowItem> shows,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = _columnsForWidth(constraints.maxWidth);
        final rows = (shows.length / columns).ceil();
        return RefreshIndicator(
          color: AppColors.accent,
          onRefresh: () => context.read<CatalogueNotifier>().loadInitial(),
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 104),
            itemCount: rows + (notifier.hasNextPage ? 1 : 0),
            separatorBuilder: (_, _) => const SizedBox(height: 18),
            itemBuilder: (context, index) {
              if (index >= rows) {
                return _buildLoadMore(notifier);
              }
              return _buildRow(shows, index * columns, columns);
            },
          ),
        );
      },
    );
  }

  Widget _buildRow(List<ShowItem> shows, int start, int columns) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var c = 0; c < columns; c++) ...[
          if (c > 0) const SizedBox(width: 14),
          Expanded(
            child: start + c < shows.length
                ? _buildCard(shows[start + c])
                : const SizedBox.shrink(),
          ),
        ],
      ],
    );
  }

  Widget _buildCard(ShowItem show) {
    final tag = 'catalog_${show.id}';
    return MovieCard(
      heroTag: tag,
      title: show.name,
      subtitle: '${show.yearLabel} · ${show.primaryGenre}',
      posterUrl: show.posterMedium,
      ratingLabel: show.ratingLabel,
      onTap: () => _openDetail(show, tag),
    );
  }

  Widget _buildLoadMore(CatalogueNotifier notifier) {
    if (notifier.isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: ShimmerPlaceholder(height: 52, borderRadius: 28),
      );
    }
    return Center(
      child: OutlinedButton.icon(
        onPressed: () => context.read<CatalogueNotifier>().loadMore(),
        icon: const Icon(Icons.expand_more_rounded),
        label: const Text('Load more titles'),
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

  void _clearSearch() {
    _searchController.clear();
    context.read<CatalogueNotifier>().updateQuery('');
  }

  void _resetFilters() {
    _searchController.clear();
    final notifier = context.read<CatalogueNotifier>();
    notifier.selectGenre('All');
    notifier.updateQuery('');
    notifier.loadInitial();
  }

  void _openDetail(ShowItem show, String heroTag) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ShowDetailScreen(initialShow: show, heroTag: heroTag),
      ),
    );
  }
}
