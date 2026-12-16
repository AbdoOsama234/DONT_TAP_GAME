import 'package:dont_tap/core/app_colors.dart';
import 'package:dont_tap/core/app_router.dart';
import 'package:dont_tap/core/app_sized_box.dart';
import 'package:dont_tap/core/di/di.dart';
import 'package:dont_tap/core/services/sound_service.dart';
import 'package:dont_tap/core/text_style.dart';
import 'package:dont_tap/data/storage/local/app_prefs.dart';
import 'package:dont_tap/features/componnents/custom_button.dart';
import 'package:dont_tap/features/componnents/icon_button.dart';
import 'package:dont_tap/features/componnents/show_bottom_sheet.dart';
import 'package:dont_tap/features/daily_challenge/controller/daily_challenge_cubit.dart';
import 'package:dont_tap/features/game/domain/entities/game_enums.dart';
import 'package:dont_tap/features/game/view/screens/game_screen.dart';
import 'package:dont_tap/features/game/view/widgets/dont_tap_logo.dart';
import 'package:dont_tap/features/shop/data/shop_catalog.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AppPreferences _prefs = getIt<AppPreferences>();
  final SoundService _soundService = getIt<SoundService>();

  Future<void> _navigateAndRefresh(String route, {Object? arguments}) async {
    _soundService
      ..playSound(GameSoundType.tap)
      ..vibrateLight();
    if (!mounted) return;
    await Navigator.pushNamed(context, route, arguments: arguments);
    if (mounted) {
      setState(() {});
    }
  }

  void _showHowToPlay() {
    showAppBottomSheet(
      context: context,
      title: 'How to Play',
      body: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _HowToRow(
            icon: Icons.touch_app_rounded,
            color: AppColors.gameBlue,
            text: 'Follow each prompt before the timer hits zero.',
          ),
          SizedBox(height: 12),
          _HowToRow(
            icon: Icons.psychology_rounded,
            color: AppColors.neonPink,
            text: 'Watch out for deceptive ink colors and REVERSED rules!',
          ),
          SizedBox(height: 12),
          _HowToRow(
            icon: Icons.pan_tool_rounded,
            color: AppColors.gameRed,
            text: "When it says DON'T TOUCH ANYTHING, keep your hands off!",
          ),
          SizedBox(height: 12),
          _HowToRow(
            icon: Icons.screen_rotation_rounded,
            color: AppColors.neonCyan,
            text: 'Shake or tilt your phone when motion prompts appear.',
          ),
        ],
      ),
      buttonTitle: 'Got It!',
      onTap: () => Navigator.pop(context),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bestScore = _prefs.bestScore;
    final coins = _prefs.coins;
    final unlockedLevel = _prefs.unlockedLevel;
    final todayKey = DailyChallengeCubit.dateKeyFor(DateTime.now());
    final dailyDone = _prefs.dailyCompletedDate == todayKey;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: ShopCatalog.gradientForTheme(_prefs.selectedTheme),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            child: Column(
              children: [
                // Top Bar: Coins, Best Score, How-To-Play & Settings
                Row(
                  children: [
                    _PillBadge(
                      icon: Icons.monetization_on_rounded,
                      color: AppColors.neonGold,
                      value: '$coins',
                      onTap: () => _navigateAndRefresh(Routes.shopScreen),
                    ),
                    const SizedBox(width: 10),
                    _PillBadge(
                      icon: Icons.emoji_events_rounded,
                      color: AppColors.neonCyan,
                      value: '$bestScore',
                    ),
                    const Spacer(),
                    AppIcon(
                      onTap: () =>
                          _navigateAndRefresh(Routes.achievementsScreen),
                      icon: const Icon(
                        Icons.military_tech_rounded,
                        color: AppColors.neonGold,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    AppIcon(
                      onTap: _showHowToPlay,
                      icon: const Icon(
                        Icons.help_outline_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    AppIcon(
                      onTap: () => _navigateAndRefresh(Routes.settingsScreen),
                      icon: const Icon(
                        Icons.settings_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ],
                ),
                AppSizedBox.h5,
                const DontTapLogo(scale: 1.15),
                const SizedBox(height: 8),
                Text(
                  'One wrong tap ends the run!'.tr(),
                  style: AppTextStyle.body.copyWith(color: AppColors.textSub),
                ),
                AppSizedBox.h4,

                // Best Score Showcase Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.cardSurface.withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: AppColors.purpleAccent.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.neonCyan.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.bolt_rounded,
                          color: AppColors.neonCyan,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'BEST SCORE'.tr(),
                              style: AppTextStyle.smallBody.copyWith(
                                color: AppColors.textSub,
                                letterSpacing: 1.1,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              '$bestScore pts',
                              style: AppTextStyle.headline.copyWith(
                                color: AppColors.white,
                                fontSize: 24,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.purpleAccent.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          'LVL $unlockedLevel',
                          style: AppTextStyle.subTitle.copyWith(
                            color: AppColors.neonCyan,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                AppSizedBox.h3,

                // Primary Action: Play Endless
                CustomButton(
                  text: 'PLAY ENDLESS'.tr(),
                  height: 60,
                  radius: 18,
                  fontsize: 16,
                  fontweight: FontWeight.w800,
                  butcolor: AppColors.primary,
                  iconRight: const Icon(
                    Icons.play_arrow_rounded,
                    color: Colors.white,
                    size: 28,
                  ),
                  onTap: () => _navigateAndRefresh(
                    Routes.gameScreen,
                    arguments: const GameLaunchArgs(mode: GameMode.endless),
                  ),
                ),
                AppSizedBox.h2,

                // Levels Button
                CustomButton(
                  text: 'LEVELS'.tr(),
                  height: 56,
                  radius: 18,
                  fontsize: 15,
                  fontweight: FontWeight.w700,
                  butcolor: AppColors.purpleAccent,
                  iconRight: const Icon(
                    Icons.layers_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                  onTap: () => _navigateAndRefresh(Routes.levelsScreen),
                ),
                AppSizedBox.h2,

                // Daily Challenge Banner Card
                GestureDetector(
                  onTap: () => _navigateAndRefresh(Routes.dailyChallengeScreen),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppColors.cardSurfaceLight,
                          AppColors.purpleDark.withValues(alpha: 0.7),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.neonGold.withValues(alpha: 0.55),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.neonGold.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.calendar_today_rounded,
                            color: AppColors.neonGold,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Daily Challenge'.tr(),
                                style: AppTextStyle.smallHeadline,
                              ),
                              Text(
                                dailyDone
                                    ? 'Completed today! Claim your reward'
                                    : '8 deceptive rounds • Bonus Coins',
                                style: AppTextStyle.smallBody.copyWith(
                                  color: dailyDone
                                      ? AppColors.gameGreen
                                      : AppColors.textSub,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.arrow_forward_ios_rounded,
                          color: AppColors.neonGold,
                          size: 18,
                        ),
                      ],
                    ),
                  ),
                ),
                AppSizedBox.h2,

                // Bottom Row: Shop & Settings
                Row(
                  children: [
                    Expanded(
                      child: _QuickMenuTile(
                        title: 'Shop'.tr(),
                        subtitle: 'Skins & Themes',
                        icon: Icons.storefront_rounded,
                        accent: AppColors.neonGold,
                        onTap: () => _navigateAndRefresh(Routes.shopScreen),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _QuickMenuTile(
                        title: 'Settings'.tr(),
                        subtitle: 'Audio & Ads',
                        icon: Icons.tune_rounded,
                        accent: AppColors.neonCyan,
                        onTap: () => _navigateAndRefresh(Routes.settingsScreen),
                      ),
                    ),
                  ],
                ),
                AppSizedBox.h2,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PillBadge extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String value;
  final VoidCallback? onTap;

  const _PillBadge({
    required this.icon,
    required this.color,
    required this.value,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.cardSurface.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: 0.45)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(width: 6),
            Text(
              value,
              style: AppTextStyle.subTitle.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickMenuTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accent;
  final VoidCallback onTap;

  const _QuickMenuTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.cardSurface.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: accent, size: 22),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyle.title.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyle.smallHint.copyWith(
                      fontSize: 10,
                      color: AppColors.textSub,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HowToRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String text;

  const _HowToRow({
    required this.icon,
    required this.color,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: AppTextStyle.body.copyWith(color: AppColors.textMain),
          ),
        ),
      ],
    );
  }
}
