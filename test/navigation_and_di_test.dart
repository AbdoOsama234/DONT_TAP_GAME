import 'package:dont_tap/core/app_cubit/app_cubit.dart';
import 'package:dont_tap/core/app_router.dart';
import 'package:dont_tap/core/di/di.dart';
import 'package:dont_tap/core/services/monetization_service.dart';
import 'package:dont_tap/core/services/sensor_service.dart';
import 'package:dont_tap/core/services/sound_service.dart';
import 'package:dont_tap/core/theme_manager.dart';
import 'package:dont_tap/data/storage/local/app_prefs.dart';
import 'package:dont_tap/features/daily_challenge/controller/daily_challenge_cubit.dart';
import 'package:dont_tap/features/game/controller/game_cubit.dart';
import 'package:dont_tap/features/levels/controller/level_cubit.dart';
import 'package:dont_tap/features/settings/controller/settings_cubit.dart';
import 'package:dont_tap/features/shop/controller/shop_cubit.dart';
import 'package:dont_tap/my_app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    await getIt.reset();
    SharedPreferences.setMockInitialValues({'total_coins': 250});
    await configureDependencies();
  });

  tearDown(() async {
    MyApp.appContext = null;
    await getIt.reset();
  });

  test('DI resolves all services and Cubits cleanly', () {
    expect(getIt<AppPreferences>(), isNotNull);
    expect(getIt<AppCubit>(), isNotNull);
    expect(getIt<SoundService>(), isNotNull);
    expect(getIt<SensorService>(), isNotNull);
    expect(getIt<MonetizationService>(), isNotNull);
    expect(getIt<GameCubit>(), isNotNull);
    expect(getIt<LevelCubit>(), isNotNull);
    expect(getIt<ShopCubit>(), isNotNull);
    expect(getIt<SettingsCubit>(), isNotNull);
    expect(getIt<DailyChallengeCubit>(), isNotNull);
  });

  testWidgets('Home -> Levels, Shop, Settings, Daily Challenge navigation', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      BlocProvider(
        create: (_) => getIt<AppCubit>(),
        child: MaterialApp(
          navigatorKey: navigatorKey,
          theme: lightTheme(),
          onGenerateRoute: AppRouter.generatedRoute,
          initialRoute: Routes.homeScreen,
          builder: (context, child) {
            MyApp.appContext = context;
            return child!;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text("DON'T TAP!"), findsOneWidget);
    expect(find.text('PLAY ENDLESS'), findsOneWidget);
    expect(find.text('LEVELS'), findsOneWidget);

    // Navigate to Levels
    await tester.ensureVisible(find.text('LEVELS'));
    await tester.tap(find.text('LEVELS'));
    await tester.pumpAndSettle();
    expect(find.text('First Reflex'), findsOneWidget);

    // Back to Home
    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
    await tester.pumpAndSettle();

    // Navigate to Shop and buy Neon Pulse (100 coins from 250)
    await tester.ensureVisible(find.text('Shop'));
    await tester.tap(find.text('Shop'));
    await tester.pumpAndSettle();
    expect(find.text('Neon Pulse'), findsOneWidget);
    await tester.tap(find.text('100 Coins'));
    await tester.pumpAndSettle();
    expect(getIt<AppPreferences>().selectedSkin, 'neon_pulse');
    expect(getIt<AppPreferences>().coins, 150);

    // Back to Home
    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
    await tester.pumpAndSettle();

    // Navigate to Settings
    await tester.tap(find.byIcon(Icons.settings_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Sound Effects'), findsOneWidget);
    expect(find.text('Privacy Policy'), findsOneWidget);

    // Back to Home
    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded));
    await tester.pumpAndSettle();

    // Navigate to Daily Challenge
    await tester.ensureVisible(find.text('Daily Challenge'));
    await tester.tap(find.text('Daily Challenge'));
    await tester.pumpAndSettle();
    expect(find.text('Daily Gauntlet'), findsOneWidget);
  });

  testWidgets('Endless gameplay screen launches, pauses, and resumes', (
    tester,
  ) async {
    await tester.pumpWidget(
      BlocProvider(
        create: (_) => getIt<AppCubit>(),
        child: MaterialApp(
          navigatorKey: navigatorKey,
          theme: lightTheme(),
          onGenerateRoute: AppRouter.generatedRoute,
          initialRoute: Routes.homeScreen,
          builder: (context, child) {
            MyApp.appContext = context;
            return child!;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('PLAY ENDLESS'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('SCORE'), findsOneWidget);
    expect(find.text('BLUE'), findsOneWidget);
    expect(find.text('GREEN'), findsOneWidget);
    expect(find.text('YELLOW'), findsOneWidget);
    expect(find.text('RED'), findsOneWidget);

    // Open Pause dialog
    await tester.tap(find.byIcon(Icons.pause_rounded));
    await tester.pumpAndSettle();
    expect(find.text('GAME PAUSED'), findsOneWidget);
    expect(find.text('Resume'), findsOneWidget);
    expect(find.text('Restart'), findsOneWidget);
    expect(find.text('Return Home'), findsOneWidget);

    // Return Home cleanly disposes timers without leaked timer assertions
    await tester.tap(find.text('Return Home'));
    await tester.pumpAndSettle();
    expect(find.text('PLAY ENDLESS'), findsOneWidget);
  });
}
