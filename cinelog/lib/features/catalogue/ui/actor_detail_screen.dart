import 'dart:ui';

import 'package:cinelog/core/api/api_exception.dart';
import 'package:cinelog/features/catalogue/models/cast_member.dart';
import 'package:cinelog/features/catalogue/models/show_item.dart';
import 'package:cinelog/features/catalogue/state/catalogue_notifier.dart';
import 'package:cinelog/features/catalogue/ui/show_detail_screen.dart';
import 'package:cinelog/theme/app_colors.dart';
import 'package:cinelog/widgets/cinema_image.dart';
import 'package:cinelog/widgets/empty_state.dart';
import 'package:cinelog/widgets/error_state.dart';
import 'package:cinelog/widgets/genre_chip.dart';
import 'package:cinelog/widgets/movie_card.dart';
import 'package:cinelog/widgets/shimmer_placeholder.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

/// Actor profile screen showing portrait, bio badges, and clickable filmography grid.
class ActorDetailScreen extends StatefulWidget {
  const ActorDetailScreen({
    super.key,
    required this.actor,
    required this.heroTag,
  });

  final CastMember actor;
  final String heroTag;

  @override
  State<ActorDetailScreen> createState() => _ActorDetailScreenState();
}

class _ActorDetailScreenState extends State<ActorDetailScreen> {
  List<ShowItem> _credits = const <ShowItem>[];
  bool _isLoading = true;
  ApiException? _error;

  @override
  void initState() {
    super.initState();
    _loadCredits();
  }

  Future<void> _loadCredits() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final list = await context.read<CatalogueNotifier>().fetchPersonShows(
        widget.actor.personId,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _credits = list;
        _isLoading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) {
        return;
      }
      setState(() {
        _error = e;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          _buildSliverHeader(context),
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1080),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 64),
                  child: _buildProfileAndCredits(context),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSliverHeader(BuildContext context) {
    final photo = widget.actor.photoOriginal ?? widget.actor.photoMedium;
    return SliverAppBar(
      expandedHeight: 230,
      pinned: true,
      stretch: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      flexibleSpace: FlexibleSpaceBar(
        collapseMode: CollapseMode.parallax,
        background: Stack(
          fit: StackFit.expand,
          children: [
            ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
              child: Opacity(
                opacity: 0.55,
                child: CinemaImage(imageUrl: photo, isAmbientBackdrop: true),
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

  Widget _buildProfileAndCredits(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildActorSummary(context),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Filmography', style: textTheme.titleLarge),
            if (!_isLoading && _credits.isNotEmpty)
              Text('${_credits.length} titles', style: textTheme.bodySmall),
          ],
        ),
        const SizedBox(height: 16),
        _buildCreditsSection(context),
      ],
    );
  }

  Widget _buildActorSummary(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final actor = widget.actor;
    return Transform.translate(
      offset: const Offset(0, -34),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Container(
            width: 112,
            height: 156,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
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
              tag: widget.heroTag,
              child: CinemaImage(
                imageUrl: actor.photoOriginal ?? actor.photoMedium,
                alignment: const Alignment(0, -0.25),
                borderRadius: 17,
              ),
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(actor.personName, style: textTheme.headlineMedium),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    GenreChip(label: 'as ${actor.characterName}'),
                    if (actor.country != null)
                      GenreChip(label: actor.country ?? ''),
                    if (actor.birthday != null)
                      GenreChip(label: 'Born ${actor.birthYearLabel}'),
                  ],
                ),
                const SizedBox(height: 12),
                TextButton.icon(
                  onPressed: _openProfileUrl,
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(0, 32),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  icon: const Icon(Icons.open_in_new_rounded, size: 16),
                  label: const Text('TVMaze Profile'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCreditsSection(BuildContext context) {
    if (_isLoading) {
      return _buildLoadingRow(context);
    }
    final err = _error;
    if (err != null) {
      return ErrorState(error: err, onRetry: _loadCredits);
    }
    if (_credits.isEmpty) {
      return const EmptyState(
        icon: Icons.movie_creation_outlined,
        title: 'No credits listed',
        subtitle: 'No major series credits were returned for this actor.',
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = _columnsForWidth(constraints.maxWidth);
        final rows = (_credits.length / cols).ceil();
        return Column(
          children: [
            for (var r = 0; r < rows; r++) ...[
              if (r > 0) const SizedBox(height: 18),
              _buildPosterRow(r * cols, cols),
            ],
          ],
        );
      },
    );
  }

  Widget _buildPosterRow(int start, int columns) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var c = 0; c < columns; c++) ...[
          if (c > 0) const SizedBox(width: 14),
          Expanded(
            child: start + c < _credits.length
                ? _buildCreditCard(_credits[start + c])
                : const SizedBox.shrink(),
          ),
        ],
      ],
    );
  }

  Widget _buildCreditCard(ShowItem show) {
    final tag = 'actor_credit_${widget.actor.personId}_${show.id}';
    return MovieCard(
      heroTag: tag,
      title: show.name,
      subtitle: '${show.yearLabel} · ${show.primaryGenre}',
      posterUrl: show.posterMedium,
      ratingLabel: show.ratingLabel,
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ShowDetailScreen(initialShow: show, heroTag: tag),
        ),
      ),
    );
  }

  Widget _buildLoadingRow(BuildContext context) {
    final cols = _columnsForWidth(MediaQuery.sizeOf(context).width);
    return Row(
      children: [
        for (var c = 0; c < cols; c++) ...[
          if (c > 0) const SizedBox(width: 14),
          const Expanded(
            child: AspectRatio(
              aspectRatio: 2 / 3,
              child: ShimmerPlaceholder(borderRadius: 14),
            ),
          ),
        ],
      ],
    );
  }

  int _columnsForWidth(double width) {
    if (width >= 900) {
      return 6;
    }
    if (width >= 700) {
      return 5;
    }
    if (width >= 520) {
      return 4;
    }
    if (width >= 360) {
      return 3;
    }
    return 2;
  }

  Future<void> _openProfileUrl() async {
    final uri = Uri.tryParse(widget.actor.profileUrl);
    if (uri != null) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}
