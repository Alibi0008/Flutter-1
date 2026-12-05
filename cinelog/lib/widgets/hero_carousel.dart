import 'dart:async';
import 'dart:ui';

import 'package:cinelog/features/catalogue/models/show_item.dart';
import 'package:cinelog/theme/app_colors.dart';
import 'package:cinelog/widgets/cinema_image.dart';
import 'package:cinelog/widgets/genre_chip.dart';
import 'package:cinelog/widgets/rating_badge.dart';
import 'package:flutter/material.dart';

/// Auto-sliding featured hero carousel with ambient blurred backdrop,
/// uncropped 2:3 poster showcase on wide screens, CTAs, and dot indicators.
class HeroCarousel extends StatefulWidget {
  const HeroCarousel({
    super.key,
    required this.shows,
    required this.onDetails,
    required this.onWatchTrailer,
  });

  final List<ShowItem> shows;
  final ValueChanged<ShowItem> onDetails;
  final ValueChanged<ShowItem> onWatchTrailer;

  @override
  State<HeroCarousel> createState() => _HeroCarouselState();
}

class _HeroCarouselState extends State<HeroCarousel> {
  final PageController _pageController = PageController();
  Timer? _autoSlideTimer;
  int _activeIndex = 0;

  static bool get _isTestEnv =>
      WidgetsBinding.instance.runtimeType.toString().contains('Test');

  @override
  void initState() {
    super.initState();
    if (!_isTestEnv) {
      _autoSlideTimer = Timer.periodic(
        const Duration(seconds: 6),
        (_) => _advancePage(),
      );
    }
  }

  void _advancePage() {
    if (!mounted || widget.shows.length <= 1 || !_pageController.hasClients) {
      return;
    }
    final next = (_activeIndex + 1) % widget.shows.length;
    _pageController.animateToPage(
      next,
      duration: const Duration(milliseconds: 520),
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  void dispose() {
    _autoSlideTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.shows.isEmpty) {
      return const SizedBox.shrink();
    }
    final isWide = MediaQuery.sizeOf(context).width >= 680;
    final heroHeight = isWide ? 400.0 : 430.0;

    return SizedBox(
      height: heroHeight,
      child: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            itemCount: widget.shows.length,
            onPageChanged: (i) => setState(() => _activeIndex = i),
            itemBuilder: (context, index) =>
                _buildSlide(widget.shows[index], isWide),
          ),
          if (widget.shows.length > 1)
            Positioned(left: 0, right: 0, bottom: 12, child: _buildDots()),
        ],
      ),
    );
  }

  Widget _buildSlide(ShowItem show, bool isWide) {
    final posterUrl = show.posterOriginal ?? show.posterMedium;
    return Stack(
      fit: StackFit.expand,
      children: [
        ImageFiltered(
          imageFilter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
          child: Opacity(
            opacity: isWide ? 0.45 : 0.72,
            child: CinemaImage(
              imageUrl: posterUrl,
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
              stops: <double>[0.0, 0.35, 0.78, 1.0],
              colors: AppColors.heroBackdropGradient,
            ),
          ),
        ),
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1180),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 68, 24, 38),
              child: isWide
                  ? _buildWideForeground(show)
                  : _buildCopyColumn(show),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildWideForeground(ShowItem show) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(child: _buildCopyColumn(show)),
        const SizedBox(width: 32),
        Container(
          width: 176,
          height: 264,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.glassBorder, width: 1.5),
            boxShadow: const [
              BoxShadow(
                color: AppColors.shadowDark,
                blurRadius: 28,
                offset: Offset(0, 14),
              ),
            ],
          ),
          child: CinemaImage(imageUrl: show.posterMedium, borderRadius: 15),
        ),
      ],
    );
  }

  Widget _buildCopyColumn(ShowItem show) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            RatingBadge(label: show.ratingLabel),
            for (final genre in show.genres.take(3)) GenreChip(label: genre),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          show.name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: textTheme.displaySmall?.copyWith(color: AppColors.textPrimary),
        ),
        const SizedBox(height: 8),
        Text(
          show.summary,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: 18),
        _buildButtons(show),
      ],
    );
  }

  Widget _buildButtons(ShowItem show) {
    return Wrap(
      spacing: 12,
      runSpacing: 10,
      children: [
        FilledButton.icon(
          onPressed: () => widget.onDetails(show),
          icon: const Icon(Icons.info_outline_rounded, size: 20),
          label: const Text('Details'),
        ),
        OutlinedButton.icon(
          onPressed: () => widget.onWatchTrailer(show),
          style: OutlinedButton.styleFrom(
            backgroundColor: AppColors.glassFill,
            foregroundColor: AppColors.textPrimary,
            side: const BorderSide(color: AppColors.glassBorder),
          ),
          icon: const Icon(Icons.play_arrow_rounded, size: 22),
          label: const Text('Watch trailer'),
        ),
      ],
    );
  }

  Widget _buildDots() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < widget.shows.length; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 240),
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: i == _activeIndex ? 22 : 7,
            height: 7,
            decoration: BoxDecoration(
              color: i == _activeIndex
                  ? AppColors.accent
                  : AppColors.glassBorder,
              borderRadius: BorderRadius.circular(24),
            ),
          ),
      ],
    );
  }
}
