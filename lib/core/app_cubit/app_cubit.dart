import 'dart:developer';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'package:dont_tap/core/app_cubit/app_state.dart';
import 'package:dont_tap/my_app.dart';

import '../../../../core/constants.dart';
import '../../../../data/storage/local/app_prefs.dart';

@singleton
class AppCubit extends Cubit<AppState> {
  final AppPreferences appPreferences;
  late Locale locale;
  late bool isDark;
  String currentFont = Constants.enFont;

  AppCubit(this.appPreferences) : super(AppInitial()) {
    isDark = appPreferences.isDarkMode;
    locale = Locale(appPreferences.lang);
    currentFont = locale.languageCode == Constants.arLanguage
        ? Constants.arFont
        : Constants.enFont;
    log('AppCubit initialized: lang=${locale.languageCode}, font=$currentFont');
  }

  static AppCubit get(BuildContext context) => context.read<AppCubit>();

  bool get isArSelected => locale.languageCode == Constants.arLanguage;

  void changeLang(String lang) {
    emit(LoadingChangeLanguage());
    locale = Locale(lang);
    appPreferences.lang = locale.languageCode;
    appPreferences.isLanguageSelected = true;
    MyApp.appContext?.setLocale(locale);
    updateFont(locale);
    emit(ChangeLanguage());
  }

  void changeTheme({bool? isDark}) {
    emit(LoadingChangeTheme());
    this.isDark = isDark ?? !this.isDark;
    appPreferences.isDarkMode = this.isDark;
    emit(ChangeTheme());
  }

  void updateFont(Locale locale) {
    emit(LoadingChangeFontTheme());
    currentFont = locale.languageCode == Constants.arLanguage
        ? Constants.arFont
        : Constants.enFont;
    appPreferences.font = currentFont;
    emit(ChangeFontTheme());
  }
}
