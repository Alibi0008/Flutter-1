import 'dart:ui';

import 'package:cinelog/core/api/api_exception.dart';
import 'package:cinelog/features/catalogue/models/cast_member.dart';
import 'package:cinelog/features/catalogue/models/show_item.dart';
import 'package:cinelog/features/catalogue/state/catalogue_notifier.dart';
import 'package:cinelog/features/catalogue/ui/actor_detail_screen.dart';
import 'package:cinelog/features/watchlist/state/watchlist_notifier.dart';
import 'package:cinelog/features/watchlist/ui/watch_item_form_screen.dart';
import 'package:cinelog/theme/app_colors.dart';
import 'package:cinelog/widgets/cast_avatar_card.dart';
import 'package:cinelog/widgets/cinema_image.dart';
import 'package:cinelog/widgets/error_state.dart';
import 'package:cinelog/widgets/genre_chip.dart';
import 'package:cinelog/widgets/rating_badge.dart';
import 'package:cinelog/widgets/shimmer_placeholder.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

/// Streaming details screen: ambient blurred parallax SliverAppBar, overlapping Hero poster,
/// expandable overview, live clickable Cast portraits, and centered sticky primary CTA.
class ShowDetailScreen extends StatefulWidget {
  const ShowDetailScreen({super.key, required this.initialShow, this.heroTag});

  final ShowItem initialShow;
  final String? heroTag;

  @override
  State<ShowDetailScreen> createState() => _ShowDetailScreenState();
}

class _ShowDetailScreenState extends State<ShowDetailScreen> {
  late ShowItem _show = widget.initialShow;
  List<CastMember> _cast = const <CastMember>[];
  bool _isLoadingCast = true;
  ApiException? _error;
  bool _expandedOverview = false;

  @override
  void initState() {
    super.initState();
    _refreshDetailAndCast();
  }

  Future<void> _refreshDetailAndCast() async {
    final notifier = context.read<CatalogueNotifier>();
    try {
      final fresh = await notifier.fetchDetail(widget.initialShow.id);
      if (!mounted) {
        return;
      }
      setState(() {
        _show = fresh;
        _error = null;
      });
    } on ApiException catch (e) {
      if (!mounted) {
        return;
      }
      setState(() => _error = e);
    }

    try {
      final castList = await notifier.fetchCast(widget.initialShow.id);
      if (!mounted) {
        return;
      }
      setState(() {
        _cast = castList;
        _isLoadingCast = false;
      });
    } on ApiException {
      if (!mounted) {
        return;
      }
      setState(() => _isLoadingCast = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentError = _error;
    if (currentError is NotFoundException) {
      return Scaffold(
        appBar: AppBar(),
        body: ErrorState(error: currentError, onRetry: _refreshDetailAndCast),
      );
    }
    final inWatchlist = context.watch<WatchlistNotifier>().containsShow(
      _show.id,
    );
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          _buildSliverBackdrop(context),
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 64),
                  child: _buildDetailsBody(context),
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildStickyBottomBar(context, inWatchlist),
    );
  }

  Widget _buildSliverBackdrop(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 680;
    return SliverAppBar(
      expandedHeight: 260,
      pinned: true,
      stretch: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      flexibleSpace: FlexibleSpaceBar(
        collapseMode: CollapseMode.parallax,
        background: Stack(
          fit: StackFit.expand,
          children: [
            ImageFiltered(
              imageFilter: ImageFilter.blur(
                sigmaX: isWide ? 24 : 6,
                sigmaY: isWide ? 24 : 6,
              ),
              child: Opacity(
                opacity: isWide ? 0.55 : 0.85,
                child: CinemaImage(
                  imageUrl: _show.posterOriginal ?? _show.posterMedium,
                  alignment: const Alignment(0, -0.3),
                  isAmbientBackdrop: true,
                ),
              ),
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: <double>[0.0, 0.4, 0.85, 1.0],
                  colors: AppColors.heroBackdropGradient,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailsBody(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildOverlappingHeader(context),
        const SizedBox(height: 16),
        if (_show.genres.isNotEmpty) ...[
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final genre in _show.genres) GenreChip(label: genre),
            ],
          ),
          const SizedBox(height: 24),
        ],
        Text('Storyline', style: textTheme.titleLarge),
        const SizedBox(height: 10),
        _buildExpandableOverview(context),
        const SizedBox(height: 28),
        Text('Top Cast', style: textTheme.titleLarge),
        const SizedBox(height: 14),
        _buildCastSection(context),
      ],
    );
  }

  Widget _buildOverlappingHeader(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final tag = widget.heroTag ?? 'catalog_${_show.id}';
    final runtimeLabel = _show.runtime == null ? 'Series' : '${_show.runtime}m';
    return Transform.translate(
      offset: const Offset(0, -36),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          SizedBox(
            width: 120,
            height: 180,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.glassBorder, width: 1.5),
                boxShadow: const [
                  BoxShadow(
                    color: AppColors.shadowDark,
                    blurRadius: 20,
                    offset: Offset(0, 10),
                  ),
                ],
              ),
              child: Hero(
                tag: tag,
                child: CinemaImage(
                  imageUrl: _show.posterMedium,
                  borderRadius: 15,
                ),
              ),
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RatingBadge(label: _show.ratingLabel),
                  const SizedBox(height: 8),
                  Text(_show.name, style: textTheme.headlineSmall),
                  const SizedBox(height: 6),
                  Text(
                    '${_show.yearLabel} · $runtimeLabel · ${_show.status}',
                    style: textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExpandableOverview(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final longText = _show.summary.length > 150;
    return AnimatedSize(
      duration: const Duration(milliseconds: 220),
      alignment: Alignment.topLeft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _show.summary,
            maxLines: (_expandedOverview || !longText) ? null : 3,
            overflow: (_expandedOverview || !longText)
                ? TextOverflow.visible
                : TextOverflow.ellipsis,
            style: textTheme.bodyLarge,
          ),
          if (longText)
            TextButton(
              onPressed: () =>
                  setState(() => _expandedOverview = !_expandedOverview),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 4),
              ),
              child: Text(_expandedOverview ? 'Show less' : 'Read more'),
            ),
        ],
      ),
    );
  }

  Widget _buildCastSection(BuildContext context) {
    final rowHeight = 80 + MediaQuery.textScalerOf(context).scale(46);
    if (_isLoadingCast) {
      return SizedBox(
        height: rowHeight,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: 5,
          separatorBuilder: (_, _) => const SizedBox(width: 16),
          itemBuilder: (_, _) => const Column(
            children: [
              ShimmerPlaceholder(width: 68, height: 68, borderRadius: 34),
              SizedBox(height: 8),
              ShimmerPlaceholder(width: 72, height: 12, borderRadius: 6),
            ],
          ),
        ),
      );
    }
    if (_cast.isEmpty) {
      return Text(
        'Cast details are not available for this title yet.',
        style: Theme.of(context).textTheme.bodyMedium,
      );
    }
    return SizedBox(
      height: rowHeight,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _cast.length,
        separatorBuilder: (_, _) => const SizedBox(width: 14),
        itemBuilder: (context, index) {
          final member = _cast[index];
          final actorTag = 'actor_${_show.id}_${member.personId}';
          return CastAvatarCard(
            member: member,
            heroTag: actorTag,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) =>
                    ActorDetailScreen(actor: member, heroTag: actorTag),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStickyBottomBar(BuildContext context, bool inWatchlist) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          border: const Border(top: BorderSide(color: AppColors.border)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: inWatchlist
                            ? null
                            : () => _openAddForm(context),
                        icon: Icon(
                          inWatchlist
                              ? Icons.check_rounded
                              : Icons.bookmark_add_rounded,
                        ),
                        label: Text(
                          inWatchlist ? 'In Watchlist' : 'Add to Watchlist',
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    OutlinedButton(
                      onPressed: _openExternal,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                      ),
                      child: const Icon(Icons.play_circle_outline_rounded),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openAddForm(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => WatchItemFormScreen(prefillShow: _show),
      ),
    );
  }

  Future<void> _openExternal() async {
    final uri = Uri.tryParse(_show.officialSite ?? _show.tvmazeUrl);
    if (uri != null) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}
