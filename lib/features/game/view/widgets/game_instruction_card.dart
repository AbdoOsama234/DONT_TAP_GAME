import 'package:dont_tap/core/app_colors.dart';
import 'package:dont_tap/core/text_style.dart';
import 'package:dont_tap/features/game/domain/engine/challenge_validator.dart';
import 'package:dont_tap/features/game/domain/entities/challenge.dart';
import 'package:dont_tap/features/game/domain/entities/game_enums.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'challenge_localizer.dart';
import 'game_color_helper.dart';

class GameInstructionCard extends StatelessWidget {
  final Challenge challenge;
  final ChallengeProgress progress;
  final bool isMemorizing;

  const GameInstructionCard({
    super.key,
    required this.challenge,
    required this.progress,
    this.isMemorizing = false,
  });

  Color _badgeColor() {
    switch (challenge.type) {
      case ChallengeType.dontTouch:
        return AppColors.gameRed;
      case ChallengeType.reversedInstruction:
        return AppColors.neonPink;
      case ChallengeType.tapOpposite:
        return AppColors.purpleAccent;
      case ChallengeType.shakePhone:
      case ChallengeType.tiltPhone:
        return AppColors.neonCyan;
      case ChallengeType.memorizeSequence:
        return AppColors.neonGold;
      case ChallengeType.tapFast:
        return AppColors.orange;
      default:
        return AppColors.purpleAccent;
    }
  }

  @override
  Widget build(BuildContext context) {
    final badgeColor = _badgeColor();
    final inkColor = challenge.displayColor?.primaryColor ?? AppColors.textMain;
    final mainText = isMemorizing
        ? 'WATCH THE SEQUENCE!'.tr()
        : ChallengeLocalizer.instruction(context, challenge);
    final subText = ChallengeLocalizer.subtitle(context, challenge);

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      child: Container(
        key: ValueKey('${challenge.id}_$isMemorizing'),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        decoration: BoxDecoration(
          color: AppColors.cardSurface.withValues(alpha: 0.94),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: badgeColor.withValues(alpha: 0.65),
            width: 1.8,
          ),
          boxShadow: [
            BoxShadow(
              color: badgeColor.withValues(alpha: 0.22),
              blurRadius: 20,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (challenge.badgeText != null)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: badgeColor.withValues(alpha: 0.6)),
                ),
                child: Text(
                  isMemorizing ? 'MEMORIZE'.tr() : challenge.badgeText!.tr(),
                  style: AppTextStyle.smallBody.copyWith(
                    color: badgeColor,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
            const SizedBox(height: 12),
            Text(
              mainText,
              textAlign: TextAlign.center,
              style: AppTextStyle.headline.copyWith(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: isMemorizing ? AppColors.neonGold : inkColor,
                height: 1.2,
              ),
            ),
            if (subText != null) ...[
              const SizedBox(height: 8),
              Text(
                isMemorizing
                    ? 'Buttons unlock right after the flash...'.tr()
                    : subText,
                textAlign: TextAlign.center,
                style: AppTextStyle.body.copyWith(
                  color: AppColors.textSub,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
            if (challenge.requiredCount > 1) ...[
              const SizedBox(height: 12),
              _ProgressPips(
                total: challenge.requiredCount,
                completed: progress.count,
                color: badgeColor,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ProgressPips extends StatelessWidget {
  final int total;
  final int completed;
  final Color color;

  const _ProgressPips({
    required this.total,
    required this.completed,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 6,
      runSpacing: 6,
      children: List.generate(total, (index) {
        final filled = index < completed;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          width: 18,
          height: 8,
          decoration: BoxDecoration(
            color: filled ? color : Colors.white.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(6),
            boxShadow: filled
                ? [
                    BoxShadow(
                      color: color.withValues(alpha: 0.6),
                      blurRadius: 6,
                    ),
                  ]
                : null,
          ),
        );
      }),
    );
  }
}
