import 'package:dont_tap/core/app_colors.dart';
import 'package:dont_tap/core/text_style.dart';
import 'package:dont_tap/features/game/domain/entities/level_config.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class LevelCard extends StatelessWidget {
  final LevelConfig level;
  final bool isUnlocked;
  final bool isCompleted;
  final int stars;
  final int bestScore;
  final VoidCallback? onTap;

  const LevelCard({
    super.key,
    required this.level,
    required this.isUnlocked,
    required this.isCompleted,
    required this.stars,
    required this.bestScore,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final borderColor = isCompleted
        ? AppColors.gameGreen.withValues(alpha: 0.7)
        : (isUnlocked
              ? AppColors.purpleAccent.withValues(alpha: 0.7)
              : Colors.white.withValues(alpha: 0.08));

    return GestureDetector(
      onTap: isUnlocked ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isUnlocked
              ? AppColors.cardSurface
              : AppColors.backGround2.withValues(alpha: 0.65),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: borderColor, width: 1.5),
          boxShadow: isUnlocked
              ? [
                  BoxShadow(
                    color: borderColor.withValues(alpha: 0.18),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: isUnlocked
                    ? (isCompleted
                          ? const LinearGradient(
                              colors: [
                                AppColors.gameGreen,
                                AppColors.gameGreenDark,
                              ],
                            )
                          : AppColors.purpleGradient)
                    : null,
                color: isUnlocked ? null : Colors.white.withValues(alpha: 0.06),
              ),
              child: Center(
                child: isUnlocked
                    ? Text(
                        '${level.levelNumber}',
                        style: AppTextStyle.subHeadline.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      )
                    : const Icon(
                        Icons.lock_rounded,
                        color: AppColors.darkGrey,
                        size: 24,
                      ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _localizedLevelName(level),
                          style: AppTextStyle.smallHeadline.copyWith(
                            color: isUnlocked
                                ? AppColors.textMain
                                : AppColors.darkGrey,
                          ),
                        ),
                      ),
                      if (isCompleted)
                        const Icon(
                          Icons.verified_rounded,
                          color: AppColors.gameGreen,
                          size: 18,
                        ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    level.description.tr(),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyle.smallBody.copyWith(
                      color: isUnlocked
                          ? AppColors.textSub
                          : AppColors.darkGrey,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      ...List.generate(3, (index) {
                        final earned = index < stars;
                        return Icon(
                          earned
                              ? Icons.star_rounded
                              : Icons.star_outline_rounded,
                          size: 18,
                          color: earned
                              ? AppColors.neonGold
                              : Colors.white.withValues(alpha: 0.2),
                        );
                      }),
                      const Spacer(),
                      Text(
                        '${level.requiredRounds} ${'Rounds'.tr()} • +${level.coinReward} ${'Coins'.tr()}',
                        style: AppTextStyle.smallHint.copyWith(
                          fontSize: 10,
                          color: isUnlocked
                              ? AppColors.neonCyan
                              : AppColors.darkGrey,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _localizedLevelName(LevelConfig level) {
    final translated = level.name.tr();
    if (translated != level.name) return translated;
    return '${level.zone.title.tr()} ${'Stage'.tr()} ${level.levelNumber}';
  }
}
