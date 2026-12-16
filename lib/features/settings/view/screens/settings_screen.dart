import 'package:dont_tap/core/app_colors.dart';
import 'package:dont_tap/core/app_cubit/app_cubit.dart';
import 'package:dont_tap/core/constants.dart';
import 'package:dont_tap/core/di/di.dart';
import 'package:dont_tap/core/text_style.dart';
import 'package:dont_tap/features/componnents/custom_app_bar.dart';
import 'package:dont_tap/features/componnents/show_bottom_sheet.dart';
import 'package:dont_tap/features/componnents/show_flutter_snackbar.dart';
import 'package:dont_tap/features/settings/controller/settings_cubit.dart';
import 'package:dont_tap/features/settings/controller/settings_state.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<SettingsCubit>(),
      child: const _SettingsView(),
    );
  }
}

class _SettingsView extends StatelessWidget {
  const _SettingsView();

  void _showLanguageSheet(BuildContext context) {
    final currentCode =
        EasyLocalization.of(context)?.locale.languageCode ??
        getIt<AppCubit>().locale.languageCode;
    showAppBottomSheet(
      context: context,
      title: 'Language'.tr(),
      body: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _LanguageOption(
            label: 'English',
            selected: currentCode == 'en',
            onTap: () {
              getIt<AppCubit>().changeLang('en');
              Navigator.pop(context);
            },
          ),
          const SizedBox(height: 12),
          _LanguageOption(
            label: 'العربية',
            selected: currentCode == 'ar',
            onTap: () {
              getIt<AppCubit>().changeLang('ar');
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  void _showPrivacyPolicy(BuildContext context) {
    showAppBottomSheet(
      context: context,
      title: 'Privacy Policy'.tr(),
      body: Text(
        'privacy_policy_body'.tr(),
        style: AppTextStyle.body.copyWith(
          color: AppColors.textSub,
          height: 1.5,
        ),
      ),
      buttonTitle: 'Close'.tr(),
      onTap: () => Navigator.pop(context),
    );
  }

  void _showAboutGame(BuildContext context) {
    showAppBottomSheet(
      context: context,
      title: 'About Game'.tr(),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            Constants.appName.tr(),
            style: AppTextStyle.subHeadline.copyWith(color: AppColors.neonCyan),
          ),
          const SizedBox(height: 6),
          Text(
            '${'Version'.tr()} ${Constants.appVersion}',
            style: AppTextStyle.smallBody.copyWith(color: AppColors.textSub),
          ),
          const SizedBox(height: 14),
          Text(
            'about_game_body'.tr(),
            style: AppTextStyle.body.copyWith(
              color: AppColors.textMain,
              height: 1.5,
            ),
          ),
        ],
      ),
      buttonTitle: 'Close'.tr(),
      onTap: () => Navigator.pop(context),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SettingsCubit, SettingsState>(
      listener: (context, state) {
        if (state is SettingsMonetizationFeedback) {
          AppSnackBar.show(
            message: state.message.tr(),
            type: state.success ? ToastType.success : ToastType.info,
          );
        }
      },
      builder: (context, state) {
        final cubit = SettingsCubit.get(context);

        return Scaffold(
          appBar: CustomAppBar(title: 'Settings'.tr()),
          body: Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              gradient: AppColors.backgroundGradient,
            ),
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              children: [
                _SettingsSwitchTile(
                  icon: Icons.volume_up_rounded,
                  iconColor: AppColors.neonCyan,
                  title: 'Sound Effects'.tr(),
                  subtitle: 'Play tap, win, and alert audio'.tr(),
                  value: cubit.soundEnabled,
                  onChanged: cubit.toggleSound,
                ),
                const SizedBox(height: 12),
                _SettingsSwitchTile(
                  icon: Icons.vibration_rounded,
                  iconColor: AppColors.purpleAccent,
                  title: 'Vibration & Haptics'.tr(),
                  subtitle: 'Tactile feedback on taps and mistakes'.tr(),
                  value: cubit.vibrationEnabled,
                  onChanged: cubit.toggleVibration,
                ),
                const SizedBox(height: 12),
                _SettingsActionTile(
                  icon: Icons.language_rounded,
                  iconColor: AppColors.gameGreen,
                  title: 'Language'.tr(),
                  subtitle:
                      (EasyLocalization.of(context)?.locale.languageCode ??
                              getIt<AppCubit>().locale.languageCode) ==
                          'ar'
                      ? 'العربية'
                      : 'English',
                  onTap: () => _showLanguageSheet(context),
                ),
                const SizedBox(height: 20),
                Text(
                  'MONETIZATION & STORE'.tr(),
                  style: AppTextStyle.smallHint.copyWith(
                    fontSize: 11,
                    color: AppColors.textSub,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.1,
                  ),
                ),
                const SizedBox(height: 10),
                _SettingsActionTile(
                  icon: Icons.block_rounded,
                  iconColor: AppColors.neonGold,
                  title: cubit.removeAdsPurchased
                      ? 'Ads Removed'.tr()
                      : 'Remove Ads'.tr(),
                  subtitle: cubit.removeAdsPurchased
                      ? 'Ad-free experience active'.tr()
                      : (cubit.isAdsConfigured
                            ? 'One-time purchase'.tr()
                            : 'Store SKU ready for production setup'.tr()),
                  trailing: cubit.removeAdsPurchased
                      ? const Icon(
                          Icons.check_circle_rounded,
                          color: AppColors.gameGreen,
                        )
                      : null,
                  onTap: cubit.removeAdsPurchased
                      ? () {}
                      : cubit.purchaseRemoveAds,
                ),
                const SizedBox(height: 12),
                _SettingsActionTile(
                  icon: Icons.restore_rounded,
                  iconColor: AppColors.neonCyan,
                  title: 'Restore Purchases'.tr(),
                  subtitle: 'Recover previous Remove Ads entitlement'.tr(),
                  onTap: cubit.restorePurchases,
                ),
                const SizedBox(height: 20),
                Text(
                  'LEGAL & INFO'.tr(),
                  style: AppTextStyle.smallHint.copyWith(
                    fontSize: 11,
                    color: AppColors.textSub,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.1,
                  ),
                ),
                const SizedBox(height: 10),
                _SettingsActionTile(
                  icon: Icons.privacy_tip_rounded,
                  iconColor: AppColors.neonPink,
                  title: 'Privacy Policy'.tr(),
                  subtitle: 'How local data & sensors are handled'.tr(),
                  onTap: () => _showPrivacyPolicy(context),
                ),
                const SizedBox(height: 12),
                _SettingsActionTile(
                  icon: Icons.info_outline_rounded,
                  iconColor: AppColors.purpleAccent,
                  title: 'About Game'.tr(),
                  subtitle: "${"DON'T TAP!".tr()} v${Constants.appVersion}",
                  onTap: () => _showAboutGame(context),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SettingsSwitchTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SettingsSwitchTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyle.smallHeadline.copyWith(fontSize: 15),
                ),
                Text(
                  subtitle,
                  style: AppTextStyle.smallBody.copyWith(
                    color: AppColors.textSub,
                  ),
                ),
              ],
            ),
          ),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}

class _SettingsActionTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback onTap;

  const _SettingsActionTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    this.trailing,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.cardSurface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyle.smallHeadline.copyWith(fontSize: 15),
                  ),
                  Text(
                    subtitle,
                    style: AppTextStyle.smallBody.copyWith(
                      color: AppColors.textSub,
                    ),
                  ),
                ],
              ),
            ),
            trailing ??
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: AppColors.textSub,
                  size: 16,
                ),
          ],
        ),
      ),
    );
  }
}

class _LanguageOption extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _LanguageOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.purpleAccent.withValues(alpha: 0.16)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected
                ? AppColors.purpleAccent
                : Colors.white.withValues(alpha: 0.12),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: AppTextStyle.title),
            Icon(
              selected
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              color: selected ? AppColors.neonCyan : AppColors.textSub,
            ),
          ],
        ),
      ),
    );
  }
}
