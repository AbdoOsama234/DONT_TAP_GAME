import 'package:dont_tap/core/app_colors.dart';
import 'package:dont_tap/core/text_style.dart';
import 'package:dont_tap/features/componnents/icon_button.dart';
import 'package:dont_tap/features/game/domain/entities/game_enums.dart';
import 'package:dont_tap/features/game/domain/entities/level_config.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class GameScoreHeader extends StatelessWidget {
  final GameMode mode;
  final LevelConfig? levelConfig;
  final int round;
  final int score;
  final int streak;
  final VoidCallback onPause;

  const GameScoreHeader({
    super.key,
    required this.mode,
    this.levelConfig,
    required this.round,
    required this.score,
    required this.streak,
    required this.onPause,
  });

  @override
  Widget build(BuildContext context) {
    final roundLabel = levelConfig != null
        ? '$round/${levelConfig!.requiredRounds}'
        : '$round';

    return Row(
      children: [
        AppIcon(
          onTap: onPause,
          icon: const Icon(Icons.pause_rounded, color: Colors.white, size: 20),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.cardSurface.withValues(alpha: 0.9),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _StatItem(
                  label: 'SCORE'.tr(),
                  value: '$score',
                  valueColor: AppColors.neonCyan,
                ),
                _StatItem(
                  label: mode == GameMode.level
                      ? '${'LEVEL'.tr()} ${levelConfig?.levelNumber ?? 1}'
                      : (mode == GameMode.daily ? 'DAILY'.tr() : 'ROUND'.tr()),
                  value: roundLabel,
                  valueColor: AppColors.white,
                ),
                _StatItem(
                  label: 'STREAK'.tr(),
                  value: '${streak}x',
                  valueColor: streak >= 3
                      ? AppColors.neonGold
                      : AppColors.textSub,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;

  const _StatItem({
    required this.label,
    required this.value,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: AppTextStyle.smallHint.copyWith(
            fontSize: 9.5,
            color: AppColors.textSub,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: AppTextStyle.smallHeadline.copyWith(
            color: valueColor,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}
