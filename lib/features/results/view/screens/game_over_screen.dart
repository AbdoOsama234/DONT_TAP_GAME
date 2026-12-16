import 'package:dont_tap/core/app_colors.dart';
import 'package:dont_tap/core/app_router.dart';
import 'package:dont_tap/core/app_sized_box.dart';
import 'package:dont_tap/core/di/di.dart';
import 'package:dont_tap/core/services/monetization_service.dart';
import 'package:dont_tap/core/text_style.dart';
import 'package:dont_tap/features/componnents/custom_button.dart';
import 'package:dont_tap/features/game/domain/entities/game_enums.dart';
import 'package:dont_tap/features/results/view/widgets/result_stat_card.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

enum GameOverAction { retry, extraChance, home }

class GameOverArgs {
  final GameMode mode;
  final int finalScore;
  final int bestScore;
  final int coinsEarned;
  final int roundReached;
  final int? levelNumber;
  final bool canUseExtraChance;
  final String reason;

  const GameOverArgs({
    required this.mode,
    required this.finalScore,
    required this.bestScore,
    required this.coinsEarned,
    required this.roundReached,
    this.levelNumber,
    required this.canUseExtraChance,
    required this.reason,
  });
}

class GameOverScreen extends StatefulWidget {
  final GameOverArgs args;

  const GameOverScreen({super.key, required this.args});

  @override
  State<GameOverScreen> createState() => _GameOverScreenState();
}

class _GameOverScreenState extends State<GameOverScreen> {
  final MonetizationService _monetizationService = getIt<MonetizationService>();

  @override
  void initState() {
    super.initState();
    // Respectful interstitial hook only after game ends (never mid-round).
    _monetizationService.showInterstitialIfEligible();
  }

  @override
  Widget build(BuildContext context) {
    final isNewBest =
        widget.args.mode == GameMode.endless &&
        widget.args.finalScore > 0 &&
        widget.args.finalScore >= widget.args.bestScore;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          Navigator.pushNamedAndRemoveUntil(
            context,
            Routes.homeScreen,
            (route) => false,
          );
        }
      },
      child: Scaffold(
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: AppColors.backgroundGradient,
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AppColors.gameRed.withValues(alpha: 0.16),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.gameRed.withValues(alpha: 0.55),
                        width: 2,
                      ),
                    ),
                    child: const Icon(
                      Icons.close_rounded,
                      color: AppColors.gameRed,
                      size: 46,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'GAME OVER'.tr(),
                    style: AppTextStyle.headline.copyWith(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    widget.args.reason.tr(),
                    textAlign: TextAlign.center,
                    style: AppTextStyle.title.copyWith(
                      color: AppColors.gameRed,
                    ),
                  ),
                  if (isNewBest) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.neonGold.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.neonGold),
                      ),
                      child: Text(
                        'NEW BEST SCORE!'.tr(),
                        style: AppTextStyle.smallBody.copyWith(
                          color: AppColors.neonGold,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                  AppSizedBox.h3,
                  Row(
                    children: [
                      Expanded(
                        child: ResultStatCard(
                          label: 'Final Score'.tr(),
                          value: '${widget.args.finalScore}',
                          icon: Icons.bolt_rounded,
                          accentColor: AppColors.neonCyan,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ResultStatCard(
                          label: 'Best Score'.tr(),
                          value: '${widget.args.bestScore}',
                          icon: Icons.emoji_events_rounded,
                          accentColor: AppColors.purpleAccent,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: ResultStatCard(
                          label: 'Earned Coins'.tr(),
                          value: '+${widget.args.coinsEarned}',
                          icon: Icons.monetization_on_rounded,
                          accentColor: AppColors.neonGold,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ResultStatCard(
                          label: 'Round Reached'.tr(),
                          value: '${widget.args.roundReached}',
                          icon: Icons.flag_rounded,
                          accentColor: AppColors.gameGreen,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  if (widget.args.canUseExtraChance) ...[
                    CustomButton(
                      text: _monetizationService.isAdsConfigured
                          ? 'Watch Ad • Extra Chance'.tr()
                          : 'Extra Chance (Demo Ad)'.tr(),
                      height: 54,
                      radius: 16,
                      butcolor: AppColors.neonGold,
                      txtcolor: AppColors.black,
                      fontweight: FontWeight.w800,
                      iconRight: const Icon(
                        Icons.ondemand_video_rounded,
                        color: AppColors.black,
                      ),
                      onTap: () =>
                          Navigator.pop(context, GameOverAction.extraChance),
                    ),
                    const SizedBox(height: 12),
                  ],
                  CustomButton(
                    text: 'Retry'.tr(),
                    height: 56,
                    radius: 16,
                    butcolor: AppColors.primary,
                    fontweight: FontWeight.w800,
                    iconRight: const Icon(
                      Icons.replay_rounded,
                      color: Colors.white,
                    ),
                    onTap: () => Navigator.pop(context, GameOverAction.retry),
                  ),
                  const SizedBox(height: 12),
                  CustomButton(
                    text: 'Return Home'.tr(),
                    height: 52,
                    radius: 16,
                    butcolor: AppColors.cardSurfaceLight,
                    iconRight: const Icon(
                      Icons.home_rounded,
                      color: Colors.white,
                    ),
                    onTap: () => Navigator.pushNamedAndRemoveUntil(
                      context,
                      Routes.homeScreen,
                      (route) => false,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
