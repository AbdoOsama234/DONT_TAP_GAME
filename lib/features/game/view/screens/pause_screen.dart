import 'dart:ui';

import 'package:dont_tap/core/app_colors.dart';
import 'package:dont_tap/core/text_style.dart';
import 'package:dont_tap/features/componnents/custom_button.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

enum PauseAction { resume, restart, home }

class PauseScreen extends StatelessWidget {
  final int round;
  final int score;

  const PauseScreen({super.key, required this.round, required this.score});

  static Future<PauseAction?> show(
    BuildContext context, {
    required int round,
    required int score,
  }) {
    return showGeneralDialog<PauseAction>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.65),
      transitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (_, _, _) {
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: PauseScreen(round: round, score: score),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 28),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.cardSurface,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(
            color: AppColors.purpleAccent.withValues(alpha: 0.55),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.5),
              blurRadius: 28,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.purpleAccent.withValues(alpha: 0.16),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.pause_rounded,
                color: AppColors.neonCyan,
                size: 34,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'GAME PAUSED'.tr(),
              style: AppTextStyle.headline.copyWith(letterSpacing: 1.2),
            ),
            const SizedBox(height: 6),
            Text(
              '${'ROUND'.tr()} $round  •  ${'SCORE'.tr()} $score',
              style: AppTextStyle.body.copyWith(color: AppColors.textSub),
            ),
            const SizedBox(height: 24),
            CustomButton(
              text: 'Resume'.tr(),
              height: 52,
              radius: 16,
              butcolor: AppColors.gameGreen,
              iconRight: const Icon(
                Icons.play_arrow_rounded,
                color: Colors.white,
              ),
              onTap: () => Navigator.pop(context, PauseAction.resume),
            ),
            const SizedBox(height: 12),
            CustomButton(
              text: 'Restart'.tr(),
              height: 52,
              radius: 16,
              butcolor: AppColors.purpleAccent,
              iconRight: const Icon(Icons.replay_rounded, color: Colors.white),
              onTap: () => Navigator.pop(context, PauseAction.restart),
            ),
            const SizedBox(height: 12),
            CustomButton(
              text: 'Return Home'.tr(),
              height: 52,
              radius: 16,
              butcolor: AppColors.cardSurfaceLight,
              iconRight: const Icon(Icons.home_rounded, color: Colors.white),
              onTap: () => Navigator.pop(context, PauseAction.home),
            ),
          ],
        ),
      ),
    );
  }
}
