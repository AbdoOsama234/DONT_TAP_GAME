import 'package:dont_tap/core/app_colors.dart';
import 'package:dont_tap/core/app_router.dart';
import 'package:dont_tap/core/app_sized_box.dart';
import 'package:dont_tap/core/text_style.dart';
import 'package:dont_tap/features/componnents/custom_button.dart';
import 'package:dont_tap/features/game/domain/entities/game_enums.dart';
import 'package:dont_tap/features/game/domain/entities/level_config.dart';
import 'package:dont_tap/features/game/view/screens/game_screen.dart';
import 'package:dont_tap/features/results/view/widgets/result_stat_card.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class LevelResultArgs {
  final GameMode mode;
  final LevelConfig levelConfig;
  final int finalScore;
  final int starsEarned;
  final int coinsEarned;
  final bool hasNextLevel;

  const LevelResultArgs({
    required this.mode,
    required this.levelConfig,
    required this.finalScore,
    required this.starsEarned,
    required this.coinsEarned,
    required this.hasNextLevel,
  });
}

class LevelResultScreen extends StatelessWidget {
  final LevelResultArgs args;

  const LevelResultScreen({super.key, required this.args});

  @override
  Widget build(BuildContext context) {
    final isDaily = args.mode == GameMode.daily;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.gameGreen.withValues(alpha: 0.16),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.gameGreen.withValues(alpha: 0.65),
                      width: 2,
                    ),
                  ),
                  child: const Icon(
                    Icons.emoji_events_rounded,
                    color: AppColors.neonGold,
                    size: 52,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  isDaily
                      ? 'DAILY CHALLENGE CLEARED!'.tr()
                      : '${'LEVEL'.tr()} ${args.levelConfig.levelNumber} ${'COMPLETE!'.tr()}',
                  textAlign: TextAlign.center,
                  style: AppTextStyle.headline.copyWith(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  args.levelConfig.name.tr(),
                  style: AppTextStyle.title.copyWith(color: AppColors.neonCyan),
                ),
                const SizedBox(height: 18),

                // Stars Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(3, (index) {
                    final earned = index < args.starsEarned;
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Icon(
                        earned
                            ? Icons.star_rounded
                            : Icons.star_outline_rounded,
                        size: 46,
                        color: earned
                            ? AppColors.neonGold
                            : Colors.white.withValues(alpha: 0.2),
                      ),
                    );
                  }),
                ),
                AppSizedBox.h3,

                Row(
                  children: [
                    Expanded(
                      child: ResultStatCard(
                        label: 'Score'.tr(),
                        value: '${args.finalScore}',
                        icon: Icons.bolt_rounded,
                        accentColor: AppColors.neonCyan,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ResultStatCard(
                        label: 'Coins Earned'.tr(),
                        value: '+${args.coinsEarned}',
                        icon: Icons.monetization_on_rounded,
                        accentColor: AppColors.neonGold,
                      ),
                    ),
                  ],
                ),
                const Spacer(),

                if (args.hasNextLevel && !isDaily) ...[
                  CustomButton(
                    text: 'Next Level'.tr(),
                    height: 56,
                    radius: 16,
                    butcolor: AppColors.gameGreen,
                    fontweight: FontWeight.w800,
                    iconRight: const Icon(
                      Icons.arrow_forward_rounded,
                      color: Colors.white,
                    ),
                    onTap: () {
                      Navigator.pushReplacementNamed(
                        context,
                        Routes.gameScreen,
                        arguments: GameLaunchArgs(
                          mode: GameMode.level,
                          levelNumber: args.levelConfig.levelNumber + 1,
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                ],
                CustomButton(
                  text: 'Replay'.tr(),
                  height: 52,
                  radius: 16,
                  butcolor: AppColors.purpleAccent,
                  iconRight: const Icon(
                    Icons.replay_rounded,
                    color: Colors.white,
                  ),
                  onTap: () {
                    Navigator.pushReplacementNamed(
                      context,
                      Routes.gameScreen,
                      arguments: GameLaunchArgs(
                        mode: args.mode,
                        levelNumber: args.levelConfig.levelNumber,
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
                CustomButton(
                  text: isDaily
                      ? 'Collect Bonus & Return'.tr()
                      : 'Back to Levels'.tr(),
                  height: 50,
                  radius: 16,
                  butcolor: AppColors.cardSurfaceLight,
                  onTap: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
