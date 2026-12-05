import 'package:cached_network_image/cached_network_image.dart';
import 'package:cinelog/theme/app_colors.dart';
import 'package:cinelog/widgets/shimmer_placeholder.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Network poster image: uses native HTML <img> on Web to bypass CDN CORS blocks,
/// and [CachedNetworkImage] with [ShimmerPlaceholder] on Android/iOS.
class CinemaImage extends StatelessWidget {
  const CinemaImage({
    super.key,
    required this.imageUrl,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    this.borderRadius = 0,
    this.isAmbientBackdrop = false,
  });

  final String? imageUrl;
  final BoxFit fit;
  final Alignment alignment;
  final double borderRadius;
  final bool isAmbientBackdrop;

  static bool get _isTestEnv =>
      WidgetsBinding.instance.runtimeType.toString().contains('Test');

  @override
  Widget build(BuildContext context) {
    final url = imageUrl;
    final Widget content;
    if (url == null || url.trim().isEmpty) {
      content = _buildFallback(context);
    } else if (_isTestEnv) {
      content = _buildTestImage(context, url);
    } else if (kIsWeb) {
      content = isAmbientBackdrop
          ? _buildWebAmbientGlow()
          : _buildWebHtmlImage(context, url);
    } else {
      content = _buildMobileCached(url);
    }

    if (borderRadius <= 0) {
      return content;
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: content,
    );
  }

  Widget _buildWebHtmlImage(BuildContext context, String url) {
    return IgnorePointer(
      child: Image.network(
        url,
        fit: fit,
        alignment: alignment,
        webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
        frameBuilder: (ctx, child, frame, wasSynchronouslyLoaded) {
          if (wasSynchronouslyLoaded || frame != null) {
            return child;
          }
          return const ShimmerPlaceholder(borderRadius: 0);
        },
        errorBuilder: (ctx, _, _) => _buildFallback(ctx),
      ),
    );
  }

  Widget _buildWebAmbientGlow() {
    return Container(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(0.35, -0.35),
          radius: 1.25,
          colors: <Color>[
            AppColors.accentMuted,
            AppColors.cinemaRedMuted,
            AppColors.surfaceElevated,
            AppColors.background,
          ],
        ),
      ),
    );
  }

  Widget _buildMobileCached(String url) {
    return CachedNetworkImage(
      imageUrl: url,
      fit: fit,
      alignment: alignment,
      fadeInDuration: const Duration(milliseconds: 220),
      placeholder: (_, _) => const ShimmerPlaceholder(borderRadius: 0),
      errorWidget: (context, _, _) => _buildFallback(context),
    );
  }

  Widget _buildTestImage(BuildContext context, String url) {
    return Image.network(
      url,
      fit: fit,
      alignment: alignment,
      errorBuilder: (ctx, _, _) => _buildFallback(ctx),
    );
  }

  Widget _buildFallback(BuildContext context) {
    return Container(
      color: AppColors.surfaceElevated,
      alignment: Alignment.center,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.local_movies_outlined,
            color: AppColors.textMuted,
            size: 28,
          ),
          const SizedBox(height: 6),
          Text(
            'CineLog',
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}
