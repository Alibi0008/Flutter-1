import 'package:cinelog/theme/app_colors.dart';
import 'package:cinelog/widgets/cinema_image.dart';
import 'package:cinelog/widgets/rating_badge.dart';
import 'package:flutter/material.dart';

/// 2:3 cinema poster card with Hero transition, corner RatingBadge, and 0.96 press scale.
class MovieCard extends StatefulWidget {
  const MovieCard({
    super.key,
    required this.heroTag,
    required this.title,
    required this.subtitle,
    required this.posterUrl,
    required this.ratingLabel,
    required this.onTap,
    this.onLongPress,
    this.bottomOverlay,
    this.width,
  });

  final String heroTag;
  final String title;
  final String subtitle;
  final String? posterUrl;
  final String ratingLabel;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final Widget? bottomOverlay;
  final double? width;

  @override
  State<MovieCard> createState() => _MovieCardState();
}

class _MovieCardState extends State<MovieCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onTap,
      onLongPress: widget.onLongPress,
      child: AnimatedScale(
        scale: _pressed ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOutCubic,
        child: SizedBox(
          width: widget.width,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildPosterFrame(),
              const SizedBox(height: 8),
              Text(
                widget.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.titleSmall,
              ),
              const SizedBox(height: 2),
              Text(
                widget.subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPosterFrame() {
    final overlay = widget.bottomOverlay;
    return AspectRatio(
      aspectRatio: 2 / 3,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.glassBorder),
          boxShadow: const [
            BoxShadow(
              color: AppColors.shadowDark,
              blurRadius: 12,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Hero(
                tag: widget.heroTag,
                child: CinemaImage(imageUrl: widget.posterUrl),
              ),
              Positioned(
                top: 8,
                right: 8,
                child: RatingBadge(label: widget.ratingLabel),
              ),
              if (overlay != null)
                Positioned(left: 0, right: 0, bottom: 0, child: overlay),
            ],
          ),
        ),
      ),
    );
  }
}
