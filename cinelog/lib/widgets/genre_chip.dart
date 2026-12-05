import 'package:cinelog/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// Reusable 24px pill chip for genres and status filters.
class GenreChip extends StatelessWidget {
  const GenreChip({
    super.key,
    required this.label,
    this.isSelected = false,
    this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    if (onTap == null) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.glassFill,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.glassBorder),
        ),
        child: Text(
          label,
          style: textTheme.labelMedium?.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      );
    }
    return FilterChip(
      label: Text(
        label,
        style: textTheme.labelMedium?.copyWith(
          color: isSelected ? scheme.onPrimary : scheme.onSurfaceVariant,
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
        ),
      ),
      selected: isSelected,
      showCheckmark: false,
      onSelected: (_) => onTap?.call(),
    );
  }
}
