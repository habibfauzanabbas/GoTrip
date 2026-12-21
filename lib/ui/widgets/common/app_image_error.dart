// GoTrip - lib/ui/widgets/common/app_image_error.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';

class AppImageError extends StatelessWidget {
  final double? width;
  final double? height;
  final bool isDark;
  final String? message;
  final IconData icon;

  const AppImageError({
    super.key,
    this.width,
    this.height,
    this.isDark = false,
    this.message,
    this.icon = Icons.landscape_rounded,
  });

  @override
  Widget build(BuildContext context) {
    final isCompact = (height != null && height! < 70) || (width != null && width! < 70);

    return Container(
      width: width,
      height: height,
      color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
      alignment: Alignment.center,
      padding: const EdgeInsets.all(8),
      child: isCompact
          ? Icon(
              icon,
              size: 22,
              color: isDark ? Colors.white38 : AppColors.textTertiary,
            )
          : Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: (height != null && height! > 140) ? 36 : 24,
                  color: isDark ? Colors.white38 : AppColors.textTertiary,
                ),
                if (message != null || (height != null && height! >= 100)) ...[
                  const SizedBox(height: 4),
                  Text(
                    message ?? 'Foto belum tersedia',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      color: isDark ? Colors.white60 : AppColors.textTertiary,
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
    );
  }
}

