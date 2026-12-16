import 'package:dont_tap/core/app_cubit/app_cubit.dart';
import 'package:dont_tap/core/app_router.dart';
import 'package:dont_tap/core/constants.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/app_cubit/app_state.dart';
import 'core/di/di.dart';
import 'core/theme_manager.dart';

GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

class MyApp extends StatelessWidget {
  static bool isDark = true;
  static BuildContext? appContext;
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [BlocProvider(create: (context) => getIt<AppCubit>())],
      child: BlocBuilder<AppCubit, AppState>(
        builder: (context, local) {
          MyApp.appContext = context;
          final cubit = getIt<AppCubit>();
          MyApp.isDark = cubit.isDark;
          return MaterialApp(
            navigatorKey: navigatorKey,
            debugShowCheckedModeBanner: false,
            onGenerateTitle: (context) {
              MyApp.appContext = context;
              return Constants.appName;
            },
            theme: lightTheme(),
            locale: cubit.locale,
            localizationsDelegates: context.localizationDelegates,
            supportedLocales: context.supportedLocales,
            onGenerateRoute: AppRouter.generatedRoute,
            initialRoute: Routes.splash,
          );
        },
      ),
    );
  }
}
