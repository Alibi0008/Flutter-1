import 'package:cinelog/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

/// Skeleton loading block and grid placeholder using [Shimmer].
/// Replaces centered spinners across all loading states.
class ShimmerPlaceholder extends StatelessWidget {
  const ShimmerPlaceholder({
    super.key,
    this.width,
    this.height,
    this.borderRadius = 16,
  });

  final double? width;
  final double? height;
  final double borderRadius;

  static bool get _isTestEnv =>
      WidgetsBinding.instance.runtimeType.toString().contains('Test');

  static Widget posterGrid({int columns = 2, int rows = 2}) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 112),
      physics: const NeverScrollableScrollPhysics(),
      itemCount: rows,
      separatorBuilder: (_, _) => const SizedBox(height: 16),
      itemBuilder: (context, _) {
        return Row(
          children: [
            for (var c = 0; c < columns; c++) ...[
              if (c > 0) const SizedBox(width: 16),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AspectRatio(
                      aspectRatio: 2 / 3,
                      child: ShimmerPlaceholder(borderRadius: 16),
                    ),
                    SizedBox(height: 8),
                    ShimmerPlaceholder(height: 14, borderRadius: 8),
                    SizedBox(height: 6),
                    ShimmerPlaceholder(width: 80, height: 12, borderRadius: 8),
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final box = Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.shimmerBase,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
    );
    if (_isTestEnv) {
      return box;
    }
    return Shimmer.fromColors(
      baseColor: AppColors.shimmerBase,
      highlightColor: AppColors.shimmerHighlight,
      child: box,
    );
  }
}
