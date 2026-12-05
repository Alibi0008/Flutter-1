import 'package:cinelog/features/catalogue/models/cast_member.dart';
import 'package:cinelog/theme/app_colors.dart';
import 'package:cinelog/widgets/cinema_image.dart';
import 'package:flutter/material.dart';

/// Circular actor avatar card with real portrait photo, character name, and press scale.
class CastAvatarCard extends StatefulWidget {
  const CastAvatarCard({
    super.key,
    required this.member,
    required this.heroTag,
    required this.onTap,
  });

  final CastMember member;
  final String heroTag;
  final VoidCallback onTap;

  @override
  State<CastAvatarCard> createState() => _CastAvatarCardState();
}

class _CastAvatarCardState extends State<CastAvatarCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 130),
        child: SizedBox(
          width: 96,
          child: Column(
            children: [
              _buildAvatar(textTheme),
              const SizedBox(height: 8),
              Text(
                widget.member.personName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: textTheme.labelMedium?.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                widget.member.characterName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAvatar(TextTheme textTheme) {
    final photo = widget.member.photoMedium;
    return Container(
      width: 68,
      height: 68,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.surfaceElevated,
        border: Border.all(color: AppColors.glassBorder, width: 1.5),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadowDark,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Hero(
        tag: widget.heroTag,
        child: ClipOval(
          child: (photo == null || photo.isEmpty)
              ? Center(
                  child: Text(
                    widget.member.personName.substring(0, 1).toUpperCase(),
                    style: textTheme.titleMedium?.copyWith(
                      color: AppColors.accent,
                    ),
                  ),
                )
              : CinemaImage(
                  imageUrl: photo,
                  alignment: const Alignment(0, -0.25),
                ),
        ),
      ),
    );
  }
}
