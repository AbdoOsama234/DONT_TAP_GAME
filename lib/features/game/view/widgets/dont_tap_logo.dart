import 'package:dont_tap/core/app_colors.dart';
import 'package:dont_tap/core/text_style.dart';
import 'package:dont_tap/features/game/domain/entities/game_enums.dart';
import 'package:flutter/material.dart';

import 'game_color_helper.dart';

class DontTapLogo extends StatelessWidget {
  final double scale;
  const DontTapLogo({super.key, this.scale = 1.0});

  @override
  Widget build(BuildContext context) {
    final tileSize = 18 * scale;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: GameButtonColor.values.map((color) {
            return Container(
              margin: EdgeInsets.symmetric(horizontal: 4 * scale),
              width: tileSize,
              height: tileSize,
              decoration: BoxDecoration(
                color: color.primaryColor,
                borderRadius: BorderRadius.circular(5 * scale),
                boxShadow: [
                  BoxShadow(
                    color: color.primaryColor.withValues(alpha: 0.55),
                    blurRadius: 10 * scale,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
        SizedBox(height: 10 * scale),
        ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [AppColors.neonCyan, AppColors.white, AppColors.neonPink],
          ).createShader(bounds),
          child: Text(
            "DON'T TAP!",
            style: AppTextStyle.headline.copyWith(
              fontSize: 30 * scale,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.8,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }
}
