import 'package:cinelog/core/api/api_exception.dart';
import 'package:cinelog/widgets/empty_state.dart';
import 'package:cinelog/widgets/error_state.dart';
import 'package:cinelog/widgets/shimmer_placeholder.dart';
import 'package:flutter/material.dart';

/// Shared four-state view wrapper using skeleton loading, [ErrorState], and [EmptyState].
class AsyncStateView extends StatelessWidget {
  const AsyncStateView({
    super.key,
    required this.isLoading,
    required this.error,
    required this.isEmpty,
    required this.emptyTitle,
    required this.emptyMessage,
    required this.emptyActionLabel,
    required this.onEmptyAction,
    required this.onRetry,
    required this.child,
  });

  final bool isLoading;
  final ApiException? error;
  final bool isEmpty;
  final String emptyTitle;
  final String emptyMessage;
  final String emptyActionLabel;
  final VoidCallback onEmptyAction;
  final VoidCallback onRetry;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (isLoading && isEmpty) {
      final w = MediaQuery.sizeOf(context).width;
      final cols = w >= 1200
          ? 7
          : (w >= 960 ? 6 : (w >= 760 ? 5 : (w >= 560 ? 4 : 3)));
      return ShimmerPlaceholder.posterGrid(columns: cols);
    }
    final currentError = error;
    if (currentError != null && isEmpty) {
      return ErrorState(error: currentError, onRetry: onRetry);
    }
    if (isEmpty) {
      return EmptyState(
        icon: Icons.movie_filter_outlined,
        title: emptyTitle,
        subtitle: emptyMessage,
        actionLabel: emptyActionLabel,
        onAction: onEmptyAction,
      );
    }
    return child;
  }
}
