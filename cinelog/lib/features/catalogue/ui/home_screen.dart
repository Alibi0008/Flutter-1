import 'package:cinelog/core/widgets/stale_banner.dart';
import 'package:cinelog/features/catalogue/models/show_item.dart';
import 'package:cinelog/features/catalogue/state/catalogue_notifier.dart';
import 'package:cinelog/features/catalogue/ui/show_detail_screen.dart';
import 'package:cinelog/theme/app_colors.dart';
import 'package:cinelog/widgets/empty_state.dart';
import 'package:cinelog/widgets/error_state.dart';
import 'package:cinelog/widgets/hero_carousel.dart';
import 'package:cinelog/widgets/movie_row.dart';
import 'package:cinelog/widgets/shimmer_placeholder.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

/// Streaming Home screen: HeroCarousel, horizontal MovieRows, scroll-reactive AppBar.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.onOpenCatalog});

  final VoidCallback onOpenCatalog;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ScrollController _scrollController = ScrollController();
  double _appBarOpacity = 0;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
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

  void _onScroll() {
    if (!_scrollController.hasClients) {
      return;
    }
    final next = (_scrollController.offset / 180).clamp(0.0, 1.0);
    if ((next - _appBarOpacity).abs() > 0.03) {
      setState(() => _appBarOpacity = next);
    }
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<CatalogueNotifier>();
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: _buildScrollAppBar(context),
      body: _buildBody(context, notifier),
    );
  }

  PreferredSizeWidget _buildScrollAppBar(BuildContext context) {
    final theme = Theme.of(context);
    final bgColor = theme.scaffoldBackgroundColor.withValues(
      alpha: _appBarOpacity * 0.94,
    );
    return AppBar(
      backgroundColor: bgColor,
      title: Row(
        children: [
          Icon(
            Icons.movie_filter_rounded,
            color: theme.colorScheme.primary,
            size: 26,
          ),
          const SizedBox(width: 8),
          Text('CINELOG', style: theme.textTheme.titleLarge),
        ],
      ),
      actions: [
        IconButton(
          onPressed: widget.onOpenCatalog,
          tooltip: 'Search catalog',
          icon: const Icon(Icons.search_rounded),
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildBody(BuildContext context, CatalogueNotifier notifier) {
    final items = notifier.items;
    if (notifier.isLoading && items.isEmpty) {
      return _buildHomeSkeleton();
    }
    final err = notifier.error;
    if (err != null && items.isEmpty) {
      return ErrorState(
        error: err,
        onRetry: () => context.read<CatalogueNotifier>().loadInitial(),
      );
    }
    if (items.isEmpty) {
      return EmptyState(
        icon: Icons.local_movies_outlined,
        title: 'Nothing available yet',
        subtitle: 'Pull to refresh or explore the catalog.',
        actionLabel: 'Reload',
        onAction: () => context.read<CatalogueNotifier>().loadInitial(),
      );
    }
    return _buildFeed(context, notifier, items);
  }

  Widget _buildFeed(
    BuildContext context,
    CatalogueNotifier notifier,
    List<ShowItem> items,
  ) {
    final featured = items.take(5).toList(growable: false);
    final trending = items.length > 1 ? items.skip(1).take(10).toList() : items;
    final topRated = List<ShowItem>.from(items)
      ..sort((a, b) => (b.rating ?? 0).compareTo(a.rating ?? 0));
    final sciFi = items
        .where(
          (s) =>
              s.genres.contains('Sci-Fi') ||
              s.genres.contains('Thriller') ||
              s.genres.contains('Crime'),
        )
        .toList(growable: false);

    return RefreshIndicator(
      color: AppColors.accent,
      onRefresh: () => context.read<CatalogueNotifier>().loadInitial(),
      child: ListView(
        controller: _scrollController,
        padding: const EdgeInsets.only(bottom: 120),
        children: [
          HeroCarousel(
            shows: featured,
            onDetails: (s) => _openDetail(s, 'hero_${s.id}'),
            onWatchTrailer: _launchTrailer,
          ),
          if (notifier.isFromCache)
            StaleBanner(
              savedAt: notifier.cachedAt,
              onRetry: () => context.read<CatalogueNotifier>().loadInitial(),
            ),
          const SizedBox(height: 24),
          MovieRow(
            title: 'Trending Now',
            shows: trending,
            heroPrefix: 'trending',
            onSelectShow: (s) => _openDetail(s, 'trending_${s.id}'),
            onSeeAll: widget.onOpenCatalog,
          ),
          const SizedBox(height: 28),
          MovieRow(
            title: 'Top Rated',
            shows: topRated.take(10).toList(growable: false),
            heroPrefix: 'top',
            onSelectShow: (s) => _openDetail(s, 'top_${s.id}'),
            onSeeAll: widget.onOpenCatalog,
          ),
          if (sciFi.isNotEmpty) ...[
            const SizedBox(height: 28),
            MovieRow(
              title: 'Sci-Fi & Thrillers',
              shows: sciFi,
              heroPrefix: 'scifi',
              onSelectShow: (s) => _openDetail(s, 'scifi_${s.id}'),
              onSeeAll: widget.onOpenCatalog,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildHomeSkeleton() {
    return ListView(
      padding: const EdgeInsets.only(bottom: 120),
      physics: const NeverScrollableScrollPhysics(),
      children: [
        const ShimmerPlaceholder(height: 400, borderRadius: 0),
        const SizedBox(height: 24),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: ShimmerPlaceholder(width: 160, height: 22, borderRadius: 8),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 210,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            scrollDirection: Axis.horizontal,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 8,
            separatorBuilder: (_, _) => const SizedBox(width: 14),
            itemBuilder: (_, _) => const ShimmerPlaceholder(
              width: 138,
              height: 207,
              borderRadius: 14,
            ),
          ),
        ),
      ],
    );
  }

  void _openDetail(ShowItem show, String heroTag) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ShowDetailScreen(initialShow: show, heroTag: heroTag),
      ),
    );
  }

  Future<void> _launchTrailer(ShowItem show) async {
    final uri = Uri.tryParse(show.officialSite ?? show.tvmazeUrl);
    if (uri != null) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}
