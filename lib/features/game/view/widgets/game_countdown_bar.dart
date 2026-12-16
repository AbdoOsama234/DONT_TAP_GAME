import 'package:dont_tap/core/app_colors.dart';
import 'package:dont_tap/core/text_style.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class GameCountdownBar extends StatelessWidget {
  final ValueListenable<int> remainingMsListenable;
  final int totalMs;
  final bool isMemorizing;

  const GameCountdownBar({
    super.key,
    required this.remainingMsListenable,
    required this.totalMs,
    this.isMemorizing = false,
  });

  @override
  Widget build(BuildContext context) {
    if (isMemorizing) {
      return Container(
        height: 18,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.neonGold.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.neonGold.withValues(alpha: 0.4)),
        ),
        child: Text(
          'MEMORIZING...'.tr(),
          style: AppTextStyle.smallHint.copyWith(
            color: AppColors.neonGold,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.2,
          ),
        ),
      );
    }

    return ValueListenableBuilder<int>(
      valueListenable: remainingMsListenable,
      builder: (context, remainingMs, _) {
        final ratio = totalMs > 0
            ? (remainingMs / totalMs).clamp(0.0, 1.0)
            : 0.0;
        final secondsText = (remainingMs / 1000).toStringAsFixed(1);

        final Color barColor;
        if (ratio > 0.5) {
          barColor = AppColors.neonCyan;
        } else if (ratio > 0.25) {
          barColor = AppColors.gameYellow;
        } else {
          barColor = AppColors.gameRed;
        }

        return Row(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  height: 12,
                  color: Colors.white.withValues(alpha: 0.1),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: FractionallySizedBox(
                      widthFactor: ratio,
                      child: Container(
                        decoration: BoxDecoration(
                          color: barColor,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [
                            BoxShadow(
                              color: barColor.withValues(alpha: 0.7),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(
              width: 44,
              child: Text(
                '${secondsText}s',
                textAlign: TextAlign.end,
                style: AppTextStyle.subTitle.copyWith(
                  color: barColor,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
