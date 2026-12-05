import 'package:cinelog/features/catalogue/models/show_item.dart';
import 'package:cinelog/widgets/movie_card.dart';
import 'package:cinelog/widgets/section_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// Horizontal streaming row with [SectionHeader] ("See all") and 2:3 [MovieCard] items.
class MovieRow extends StatelessWidget {
  const MovieRow({
    super.key,
    required this.title,
    required this.shows,
    required this.heroPrefix,
    required this.onSelectShow,
    this.onSeeAll,
  });

  final String title;
  final List<ShowItem> shows;
  final String heroPrefix;
  final ValueChanged<ShowItem> onSelectShow;
  final VoidCallback? onSeeAll;

  static bool get _isTestEnv =>
      WidgetsBinding.instance.runtimeType.toString().contains('Test');

  @override
  Widget build(BuildContext context) {
    if (shows.isEmpty) {
      return const SizedBox.shrink();
    }
    final textExtra = MediaQuery.textScalerOf(context).scale(54);
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: title, onSeeAll: onSeeAll),
        const SizedBox(height: 12),
        SizedBox(
          height: 215 + textExtra,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            scrollDirection: Axis.horizontal,
            itemCount: shows.length,
            separatorBuilder: (_, _) => const SizedBox(width: 14),
            itemBuilder: (context, index) {
              final show = shows[index];
              return MovieCard(
                width: 138,
                heroTag: '${heroPrefix}_${show.id}',
                title: show.name,
                subtitle: '${show.yearLabel} · ${show.primaryGenre}',
                posterUrl: show.posterMedium,
                ratingLabel: show.ratingLabel,
                onTap: () => onSelectShow(show),
              );
            },
          ),
        ),
      ],
    );
    if (_isTestEnv) {
      return content;
    }
    return content
        .animate()
        .fadeIn(duration: 380.ms, curve: Curves.easeOut)
        .slideY(begin: 0.06, end: 0, duration: 380.ms, curve: Curves.easeOut);
  }
}
