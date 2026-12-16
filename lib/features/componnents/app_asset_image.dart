import 'package:flutter/material.dart';
import 'package:dont_tap/core/app_colors.dart';

class AppAssetImage extends StatelessWidget {
  const AppAssetImage({
    super.key,
    required this.uri,
    this.height,
    this.fit,
    this.width,
    this.color,
    this.cacheWidth,
    this.cacheHeight,
    this.filterQuality = FilterQuality.low,
  });

  final String uri;
  final double? height;
  final double? width;
  final BoxFit? fit;
  final Color? color;
  final int? cacheWidth;
  final int? cacheHeight;
  final FilterQuality filterQuality;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      uri,
      width: width,
      height: height,
      fit: fit ?? BoxFit.cover,
      color: color,
      cacheWidth: cacheWidth,
      cacheHeight: cacheHeight,
      filterQuality: filterQuality,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          height: height ?? 48,
          width: width ?? 48,
          decoration: BoxDecoration(
            color: AppColors.cardSurface,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.sports_esports_rounded,
            color: AppColors.purpleAccent,
          ),
        );
      },
    );
  }
}
