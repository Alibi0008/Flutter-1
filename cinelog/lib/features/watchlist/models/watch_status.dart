import 'package:cinelog/core/theme/brand_colors.dart';
import 'package:flutter/material.dart';

/// Watch status for a personal watchlist entry.
enum WatchStatus {
  watching('watching', 'Watching', BrandColors.cinemaGold),
  completed('completed', 'Completed', BrandColors.emerald),
  planToWatch('plan_to_watch', 'Plan to Watch', BrandColors.infoBlue),
  dropped('dropped', 'Dropped', BrandColors.crimson);

  const WatchStatus(this.wireValue, this.label, this.color);

  final String wireValue;
  final String label;
  final Color color;

  static WatchStatus fromWire(String? raw) {
    for (final status in WatchStatus.values) {
      if (status.wireValue == raw) {
        return status;
      }
    }
    return WatchStatus.planToWatch;
  }
}
