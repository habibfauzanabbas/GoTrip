// GoTrip - lib/ui/widgets/common/app_image.dart
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

/// Widget gambar bersama untuk asset lokal (`assets/images/...`)
/// maupun URL jaringan (`http://` / `https://`).
class AppImage extends StatelessWidget {
  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final Widget? placeholder;
  final Widget? errorWidget;

  const AppImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.placeholder,
    this.errorWidget,
  });

  bool get _isNetworkUrl {
    final lower = imageUrl.trim().toLowerCase();
    return lower.startsWith('http://') || lower.startsWith('https://');
  }

  @override
  Widget build(BuildContext context) {
    final cleanPath = imageUrl.trim();
    Widget child;

    if (cleanPath.isEmpty) {
      child = _buildErrorBox();
    } else if (_isNetworkUrl) {
      child = CachedNetworkImage(
        imageUrl: cleanPath,
        width: width,
        height: height,
        fit: fit,
        fadeInDuration: Duration.zero,
        fadeOutDuration: Duration.zero,
        errorListener: (_) {},
        placeholder: (_, __) => _buildPlaceholderBox(),
        errorWidget: (_, __, ___) => _buildErrorBox(),
      );
    } else {
      child = Image.asset(
        cleanPath,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, __, ___) => _buildErrorBox(),
      );
    }

    if (borderRadius != null) {
      return ClipRRect(
        borderRadius: borderRadius!,
        child: child,
      );
    }
    return child;
  }

  Widget _buildPlaceholderBox() {
    if (placeholder != null) return placeholder!;
    return Container(
      width: width,
      height: height,
      color: AppColors.background,
      alignment: Alignment.center,
      child: const SizedBox(
        width: 22,
        height: 22,
        child: CircularProgressIndicator(strokeWidth: 2),
      ),
    );
  }

  Widget _buildErrorBox() {
    if (errorWidget != null) return errorWidget!;
    return Container(
      width: width,
      height: height,
      color: const Color(0xFFF1F5F9),
      alignment: Alignment.center,
      child: const Icon(
        Icons.landscape_rounded,
        size: 32,
        color: AppColors.textTertiary,
      ),
    );
  }
}
