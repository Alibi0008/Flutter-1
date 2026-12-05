import 'package:flutter/material.dart';

/// Banner shown when displaying cached catalogue data while offline (R30, F9).
class StaleBanner extends StatelessWidget {
  const StaleBanner({super.key, required this.savedAt, required this.onRetry});

  final DateTime? savedAt;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.tertiaryContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            Icon(Icons.cloud_off, size: 18, color: scheme.onTertiaryContainer),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Offline mode · ${_formatAge(savedAt)}',
                style: TextStyle(color: scheme.onTertiaryContainer),
              ),
            ),
            TextButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }

  static String _formatAge(DateTime? timestamp) {
    if (timestamp == null) {
      return 'showing cached catalogue';
    }
    final diff = DateTime.now().toUtc().difference(timestamp.toUtc());
    if (diff.inMinutes < 1) {
      return 'saved just now';
    }
    if (diff.inHours < 1) {
      return 'saved ${diff.inMinutes} m ago';
    }
    if (diff.inDays < 1) {
      return 'saved ${diff.inHours} h ago';
    }
    return 'saved ${diff.inDays} d ago';
  }
}
