import 'package:cinelog/theme/app_colors.dart';
import 'package:cinelog/features/auth/state/auth_notifier.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Streaming-grade onboarding screen for CineLog.
class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildPosterShowcase(),
                  const SizedBox(height: 32),
                  _buildPillTag(theme),
                  const SizedBox(height: 16),
                  Text(
                    'Cinema worth remembering.',
                    style: theme.textTheme.displaySmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Discover acclaimed films & series, track episodes effortlessly, and build your personal cinema archive.',
                    style: theme.textTheme.bodyLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),
                  FilledButton(
                    onPressed: () =>
                        context.read<AuthNotifier>().completeOnboarding(),
                    child: const Text('Get Started'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPosterShowcase() {
    return SizedBox(
      height: 184,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Transform.translate(
            offset: const Offset(-64, 12),
            child: Transform.rotate(
              angle: -0.14,
              child: _posterCard(Icons.theaters_rounded, AppColors.cinemaRed),
            ),
          ),
          Transform.translate(
            offset: const Offset(64, 12),
            child: Transform.rotate(
              angle: 0.14,
              child: _posterCard(
                Icons.local_movies_rounded,
                AppColors.infoBlue,
              ),
            ),
          ),
          _posterCard(
            Icons.movie_filter_rounded,
            AppColors.accent,
            featured: true,
          ),
        ],
      ),
    );
  }

  Widget _posterCard(IconData icon, Color tint, {bool featured = false}) {
    return Container(
      width: featured ? 112 : 96,
      height: featured ? 164 : 140,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: featured ? AppColors.accent : AppColors.border,
          width: featured ? 1.6 : 1.0,
        ),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadowDark,
            blurRadius: 24,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Icon(icon, size: featured ? 44 : 32, color: tint),
    );
  }

  Widget _buildPillTag(ThemeData theme) {
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.accentMuted,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Text(
          'CINELOG STREAMING DIARY',
          style: theme.textTheme.labelSmall?.copyWith(color: AppColors.accent),
        ),
      ),
    );
  }
}
