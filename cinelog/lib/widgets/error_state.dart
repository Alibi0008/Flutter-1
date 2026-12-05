import 'package:cinelog/core/api/api_error_mapper.dart';
import 'package:cinelog/core/api/api_exception.dart';
import 'package:flutter/material.dart';

/// Streaming-styled error state mapping [ApiException] to user recovery actions.
class ErrorState extends StatelessWidget {
  const ErrorState({super.key, required this.error, required this.onRetry});

  final ApiException error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final info = ApiErrorMapper.map(error);
    final canGoBack = info.isGone && Navigator.of(context).canPop();
    final actionLabel = canGoBack ? 'Go back' : 'Retry';
    final callback = canGoBack
        ? () => Navigator.of(context).maybePop()
        : onRetry;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: theme.colorScheme.secondaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  info.isOffline
                      ? Icons.wifi_off_rounded
                      : Icons.warning_amber_rounded,
                  size: 32,
                  color: theme.colorScheme.secondary,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                info.title,
                style: theme.textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                info.message,
                style: theme.textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              FilledButton(onPressed: callback, child: Text(actionLabel)),
            ],
          ),
        ),
      ),
    );
  }
}
