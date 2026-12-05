import 'dart:ui';

import 'package:cinelog/core/widgets/watchlist_count_badge.dart';
import 'package:cinelog/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Custom floating, blurred (BackdropFilter), rounded bottom navigation dock.
/// Uses mainAxisSize.min so it stays pinned to the bottom and never expands vertically.
class FloatingNavBar extends StatelessWidget {
  const FloatingNavBar({
    super.key,
    required this.currentIndex,
    required this.onSelect,
  });

  final int currentIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(32),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.glassFill,
                      borderRadius: BorderRadius.circular(32),
                      border: Border.all(color: AppColors.glassBorder),
                      boxShadow: const [
                        BoxShadow(
                          color: AppColors.shadowDark,
                          blurRadius: 24,
                          offset: Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        _buildItem(context, 0, Icons.home_rounded, 'Home'),
                        _buildItem(
                          context,
                          1,
                          Icons.search_rounded,
                          'Discover',
                        ),
                        _buildWatchlistItem(context, 2),
                        _buildItem(context, 3, Icons.tune_rounded, 'Settings'),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildItem(
    BuildContext context,
    int index,
    IconData icon,
    String label,
  ) {
    final active = currentIndex == index;
    return Expanded(
      child: InkWell(
        onTap: () => onSelect(index),
        borderRadius: BorderRadius.circular(24),
        child: _buildPill(
          context,
          active: active,
          iconWidget: Icon(
            icon,
            size: 22,
            color: active ? AppColors.accent : AppColors.textMuted,
          ),
          label: label,
        ),
      ),
    );
  }

  Widget _buildWatchlistItem(BuildContext context, int index) {
    final active = currentIndex == index;
    return Expanded(
      child: InkWell(
        onTap: () => onSelect(index),
        borderRadius: BorderRadius.circular(24),
        child: IconTheme(
          data: IconThemeData(
            size: 22,
            color: active ? AppColors.accent : AppColors.textMuted,
          ),
          child: _buildPill(
            context,
            active: active,
            iconWidget: WatchlistCountBadge(
              icon: active
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_border_rounded,
            ),
            label: 'Saved',
          ),
        ),
      ),
    );
  }

  Widget _buildPill(
    BuildContext context, {
    required bool active,
    required Widget iconWidget,
    required String label,
  }) {
    final textTheme = Theme.of(context).textTheme;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
      decoration: BoxDecoration(
        color: active ? AppColors.accentMuted : AppColors.transparent,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          iconWidget,
          const SizedBox(height: 3),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.labelSmall?.copyWith(
              color: active ? AppColors.accent : AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}
