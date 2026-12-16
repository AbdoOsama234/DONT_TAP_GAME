import 'package:dont_tap/core/app_colors.dart';
import 'package:dont_tap/core/app_router.dart';
import 'package:dont_tap/core/di/di.dart';
import 'package:dont_tap/core/text_style.dart';
import 'package:dont_tap/features/componnents/custom_app_bar.dart';
import 'package:dont_tap/features/game/domain/entities/game_enums.dart';
import 'package:dont_tap/features/game/view/screens/game_screen.dart';
import 'package:dont_tap/features/levels/controller/level_cubit.dart';
import 'package:dont_tap/features/levels/controller/level_state.dart';
import 'package:dont_tap/features/levels/view/widgets/level_card.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class LevelSelectionScreen extends StatelessWidget {
  const LevelSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<LevelCubit>(),
      child: const _LevelSelectionView(),
    );
  }
}

class _LevelSelectionView extends StatelessWidget {
  const _LevelSelectionView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LevelCubit, LevelState>(
      builder: (context, state) {
        final cubit = LevelCubit.get(context);
        final levels = cubit.levels;

        return Scaffold(
          appBar: CustomAppBar(title: 'Levels'.tr()),
          body: Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              gradient: AppColors.backgroundGradient,
            ),
            child: Column(
              children: [
                // Progress Summary Banner
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 8, 18, 12),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.cardSurface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.purpleAccent.withValues(alpha: 0.45),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _SummaryMetric(
                          icon: Icons.check_circle_rounded,
                          color: AppColors.gameGreen,
                          label: 'Completed'.tr(),
                          value:
                              '${cubit.completedLevels.length}/${levels.length}',
                        ),
                        Container(
                          width: 1,
                          height: 36,
                          color: Colors.white.withValues(alpha: 0.1),
                        ),
                        _SummaryMetric(
                          icon: Icons.star_rounded,
                          color: AppColors.neonGold,
                          label: 'Stars'.tr(),
                          value:
                              '${cubit.totalStarsEarned}/${cubit.maxTotalStars}',
                        ),
                        Container(
                          width: 1,
                          height: 36,
                          color: Colors.white.withValues(alpha: 0.1),
                        ),
                        _SummaryMetric(
                          icon: Icons.lock_open_rounded,
                          color: AppColors.neonCyan,
                          label: 'Unlocked'.tr(),
                          value: '${cubit.unlockedLevel}',
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(18, 6, 18, 24),
                    itemCount: levels.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final level = levels[index];
                      final unlocked = cubit.isUnlocked(level.levelNumber);
                      final completed = cubit.isCompleted(level.levelNumber);
                      final stars = cubit.starsFor(level.levelNumber);
                      final bestScore = cubit.bestScoreFor(level.levelNumber);

                      return LevelCard(
                        level: level,
                        isUnlocked: unlocked,
                        isCompleted: completed,
                        stars: stars,
                        bestScore: bestScore,
                        onTap: () async {
                          await Navigator.pushNamed(
                            context,
                            Routes.gameScreen,
                            arguments: GameLaunchArgs(
                              mode: GameMode.level,
                              levelNumber: level.levelNumber,
                            ),
                          );
                          cubit.refresh();
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String value;

  const _SummaryMetric({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 22),
        const SizedBox(height: 4),
        Text(
          value,
          style: AppTextStyle.smallHeadline.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(
          label,
          style: AppTextStyle.smallHint.copyWith(
            fontSize: 10,
            color: AppColors.textSub,
          ),
        ),
      ],
    );
  }
}
