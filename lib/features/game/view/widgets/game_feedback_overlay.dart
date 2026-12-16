import 'package:dont_tap/core/app_colors.dart';
import 'package:dont_tap/core/text_style.dart';
import 'package:flutter/material.dart';

class GameFeedbackOverlay extends StatelessWidget {
  final bool isSuccess;
  final String message;
  final String effectId;

  const GameFeedbackOverlay({
    super.key,
    required this.isSuccess,
    required this.message,
    required this.effectId,
  });

  @override
  Widget build(BuildContext context) {
    final color = isSuccess ? AppColors.gameGreen : AppColors.gameRed;
    final accent = effectId == 'star_pop'
        ? AppColors.neonGold
        : (effectId == 'shockwave' ? AppColors.neonPink : AppColors.neonCyan);

    return IgnorePointer(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.0, end: 1.0),
        duration: const Duration(milliseconds: 240),
        builder: (context, value, child) {
          return Stack(
            alignment: Alignment.center,
            children: [
              if (isSuccess && effectId != 'none')
                Container(
                  width: 150 + (value * 110),
                  height: 150 + (value * 110),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: accent.withValues(alpha: (1 - value) * 0.8),
                      width: effectId == 'shockwave' ? 10 : 5,
                    ),
                  ),
                ),
              Opacity(
                opacity: value.clamp(0.0, 1.0),
                child: Transform.scale(
                  scale: 0.7 + (0.3 * value),
                  child: child,
                ),
              ),
            ],
          );
        },
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 20),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          decoration: BoxDecoration(
            color: AppColors.backGround2.withValues(alpha: 0.94),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: color, width: 2.2),
            boxShadow: [
              BoxShadow(color: color.withValues(alpha: 0.45), blurRadius: 24),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isSuccess
                    ? (effectId == 'star_pop'
                          ? Icons.star_rounded
                          : Icons.check_circle_rounded)
                    : Icons.cancel_rounded,
                color: color,
                size: 30,
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  message,
                  textAlign: TextAlign.center,
                  style: AppTextStyle.subHeadline.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
