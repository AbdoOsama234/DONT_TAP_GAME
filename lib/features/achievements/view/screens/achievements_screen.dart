import 'package:dont_tap/core/app_colors.dart';
import 'package:dont_tap/core/di/di.dart';
import 'package:dont_tap/core/text_style.dart';
import 'package:dont_tap/data/storage/local/app_prefs.dart';
import 'package:dont_tap/features/achievements/data/achievement_service.dart';
import 'package:dont_tap/features/componnents/custom_app_bar.dart';
import 'package:dont_tap/features/componnents/show_flutter_snackbar.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class AchievementsScreen extends StatefulWidget {
  const AchievementsScreen({super.key});

  @override
  State<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends State<AchievementsScreen> {
  final AchievementService _achievementService = getIt<AchievementService>();
  final AppPreferences _prefs = getIt<AppPreferences>();

  Future<void> _claim(Achievement ach) async {
    final coins = await _achievementService.claimAchievement(ach.id);
    if (coins > 0 && mounted) {
      AppSnackBar.show(
        message: '+$coins ${'Coins'.tr()}!',
        type: ToastType.success,
      );
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final achievements = _achievementService.getAchievements();

    return Scaffold(
      appBar: CustomAppBar(
        title: 'Achievements'.tr(),
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 16),
            child: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.monetization_on_rounded,
                    color: AppColors.neonGold,
                    size: 18,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${_prefs.coins}',
                    style: AppTextStyle.subTitle.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
          itemCount: achievements.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final ach = achievements[index];
            final ratio = (ach.progress / ach.target).clamp(0.0, 1.0);
            return Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.cardSurface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: ach.isUnlocked
                      ? AppColors.neonGold.withValues(alpha: 0.6)
                      : Colors.white.withValues(alpha: 0.08),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        ach.isUnlocked
                            ? Icons.emoji_events_rounded
                            : Icons.lock_outline_rounded,
                        color: ach.isUnlocked
                            ? AppColors.neonGold
                            : AppColors.textSub,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          ach.title.tr(),
                          style: AppTextStyle.smallHeadline,
                        ),
                      ),
                      Text(
                        '+${ach.rewardCoins}c',
                        style: AppTextStyle.subTitle.copyWith(
                          color: AppColors.neonGold,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    ach.description.tr(),
                    style: AppTextStyle.smallBody.copyWith(
                      color: AppColors.textSub,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: ratio,
                      minHeight: 8,
                      backgroundColor: Colors.white.withValues(alpha: 0.1),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        ach.isUnlocked
                            ? AppColors.gameGreen
                            : AppColors.purpleAccent,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${ach.progress}/${ach.target}',
                        style: AppTextStyle.smallHint.copyWith(
                          color: AppColors.textSub,
                        ),
                      ),
                      if (ach.isUnlocked && !ach.isClaimed)
                        ElevatedButton(
                          onPressed: () => _claim(ach),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.neonGold,
                            foregroundColor: AppColors.black,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 6,
                            ),
                            minimumSize: Size.zero,
                          ),
                          child: Text(
                            'Claim'.tr(),
                            style: AppTextStyle.smallBody.copyWith(
                              color: AppColors.black,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        )
                      else if (ach.isClaimed)
                        Text(
                          'Claimed'.tr(),
                          style: AppTextStyle.smallBody.copyWith(
                            color: AppColors.gameGreen,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
