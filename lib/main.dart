import 'package:dont_tap/core/app_colors.dart';
import 'package:dont_tap/core/constants.dart';
import 'package:dont_tap/core/di/di.dart';
import 'package:dont_tap/core/services/monetization_service.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/bloc_observer.dart';
import 'data/storage/local/app_prefs.dart';
import 'my_app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  await EasyLocalization.ensureInitialized();
  Bloc.observer = MyBlocObserver();
  await configureDependencies();
  await getIt<MonetizationService>().initialize();

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
      systemNavigationBarColor: AppColors.backGround,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  runApp(
    EasyLocalization(
      supportedLocales: Constants.supportedLocales,
      path: Constants.translationsPath,
      fallbackLocale: const Locale(Constants.defaultLanguage),
      startLocale: Locale(getIt<AppPreferences>().lang),
      child: const MyApp(),
    ),
  );
}
