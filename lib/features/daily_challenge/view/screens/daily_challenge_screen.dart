import 'package:dont_tap/core/app_colors.dart';
import 'package:dont_tap/core/app_router.dart';
import 'package:dont_tap/core/app_sized_box.dart';
import 'package:dont_tap/core/di/di.dart';
import 'package:dont_tap/core/text_style.dart';
import 'package:dont_tap/features/componnents/custom_app_bar.dart';
import 'package:dont_tap/features/componnents/custom_button.dart';
import 'package:dont_tap/features/componnents/show_flutter_snackbar.dart';
import 'package:dont_tap/features/daily_challenge/controller/daily_challenge_cubit.dart';
import 'package:dont_tap/features/daily_challenge/controller/daily_challenge_state.dart';
import 'package:dont_tap/features/game/domain/entities/game_enums.dart';
import 'package:dont_tap/features/game/view/screens/game_screen.dart';
import 'package:dont_tap/features/results/view/widgets/result_stat_card.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class DailyChallengeScreen extends StatelessWidget {
  const DailyChallengeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<DailyChallengeCubit>(),
      child: const _DailyChallengeView(),
    );
  }
}

class _DailyChallengeView extends StatelessWidget {
  const _DailyChallengeView();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<DailyChallengeCubit, DailyChallengeState>(
      listener: (context, state) {
        if (state is DailyRewardClaimed) {
          AppSnackBar.show(
            message: 'collected_daily_bonus'.tr(
              namedArgs: {'coins': '${state.rewardCoins}'},
            ),
            type: ToastType.success,
          );
        }
      },
      builder: (context, state) {
        final cubit = DailyChallengeCubit.get(context);
        final config = cubit.todayConfig;
        final completed = cubit.isCompletedToday;
        final claimed = cubit.isRewardClaimedToday;

        return Scaffold(
          appBar: CustomAppBar(title: 'Daily Challenge'.tr()),
          body: Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              gradient: AppColors.backgroundGradient,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      gradient: AppColors.purpleGradient,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: AppColors.neonGold.withValues(alpha: 0.65),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.purpleAccent.withValues(alpha: 0.3),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.neonGold.withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.local_fire_department_rounded,
                            color: AppColors.neonGold,
                            size: 40,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          config.name.tr(),
                          style: AppTextStyle.headline.copyWith(fontSize: 24),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          config.description.tr(),
                          textAlign: TextAlign.center,
                          style: AppTextStyle.body.copyWith(
                            color: Colors.white.withValues(alpha: 0.85),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.25),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            completed
                                ? 'STATUS: COMPLETED TODAY'.tr()
                                : 'STATUS: READY TO PLAY'.tr(),
                            style: AppTextStyle.smallBody.copyWith(
                              color: completed
                                  ? AppColors.gameGreen
                                  : AppColors.neonGold,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  AppSizedBox.h3,
                  Row(
                    children: [
                      Expanded(
                        child: ResultStatCard(
                          label: 'Daily Streak'.tr(),
                          value: '${cubit.streak} ${'Days'.tr()}',
                          icon: Icons.bolt_rounded,
                          accentColor: AppColors.neonCyan,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ResultStatCard(
                          label: 'Bonus Chest'.tr(),
                          value: '+${cubit.dailyBonusCoins} ${'Coins'.tr()}',
                          icon: Icons.card_giftcard_rounded,
                          accentColor: AppColors.neonGold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: ResultStatCard(
                          label: 'Rounds'.tr(),
                          value: '${config.requiredRounds}',
                          icon: Icons.layers_rounded,
                          accentColor: AppColors.purpleAccent,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ResultStatCard(
                          label: 'Your Coins'.tr(),
                          value: '${cubit.totalCoins}',
                          icon: Icons.monetization_on_rounded,
                          accentColor: AppColors.gameGreen,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  if (completed && !claimed) ...[
                    CustomButton(
                      text: 'Collect +${cubit.dailyBonusCoins} Bonus Coins',
                      height: 58,
                      radius: 18,
                      butcolor: AppColors.neonGold,
                      txtcolor: AppColors.black,
                      fontweight: FontWeight.w800,
                      iconRight: const Icon(
                        Icons.card_giftcard_rounded,
                        color: AppColors.black,
                      ),
                      onTap: cubit.claimDailyReward,
                    ),
                    const SizedBox(height: 12),
                  ],
                  CustomButton(
                    text: completed
                        ? (claimed ? 'Replay Daily Challenge' : 'Play Again')
                        : 'Start Daily Challenge',
                    height: 56,
                    radius: 18,
                    butcolor: completed
                        ? AppColors.cardSurfaceLight
                        : AppColors.primary,
                    fontweight: FontWeight.w800,
                    iconRight: const Icon(
                      Icons.play_arrow_rounded,
                      color: Colors.white,
                    ),
                    onTap: () async {
                      await Navigator.pushNamed(
                        context,
                        Routes.gameScreen,
                        arguments: const GameLaunchArgs(mode: GameMode.daily),
                      );
                      cubit.refresh();
                    },
                  ),
                  AppSizedBox.h2,
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
