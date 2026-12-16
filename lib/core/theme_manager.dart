import 'package:dont_tap/core/constants.dart';
import 'package:dont_tap/core/di/di.dart';
import 'package:flutter/material.dart';

import '../data/storage/local/app_prefs.dart';
import 'app_colors.dart';
import 'text_style.dart';

ThemeData lightTheme() {
  final font = getIt<AppPreferences>().font;
  return ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.backGround,
    fontFamily: font,
    fontFamilyFallback: const [Constants.enFont, Constants.arFont],
    primaryColor: AppColors.primary,
    primaryColorLight: AppColors.primaryLight,
    primaryColorDark: AppColors.primaryDark,
    disabledColor: AppColors.darkGrey,
    splashColor: Colors.transparent,
    highlightColor: Colors.transparent,
    hoverColor: Colors.transparent,
    splashFactory: NoSplash.splashFactory,
    cardTheme: CardThemeData(
      color: AppColors.cardSurface,
      shadowColor: AppColors.shadowColor,
      elevation: 6,
      clipBehavior: Clip.hardEdge,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ),
    appBarTheme: AppBarTheme(
      centerTitle: true,
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: AppTextStyle.subHeadline.copyWith(
        color: AppColors.textMain,
        fontFamily: font,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        textStyle: AppTextStyle.title.copyWith(
          color: AppColors.textMain,
          fontFamily: font,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) return AppColors.white;
        return AppColors.textSub;
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return AppColors.purpleAccent;
        }
        return AppColors.cardSurface;
      }),
      trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
    ),
  );
}

ThemeData darkTheme() => lightTheme();
