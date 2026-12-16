import 'package:dont_tap/core/strings_manager.dart';
import 'package:dont_tap/features/achievements/view/screens/achievements_screen.dart';
import 'package:dont_tap/features/daily_challenge/view/screens/daily_challenge_screen.dart';
import 'package:dont_tap/features/game/domain/entities/game_enums.dart';
import 'package:dont_tap/features/game/view/screens/game_screen.dart';
import 'package:dont_tap/features/home/view/screens/home_screen.dart';
import 'package:dont_tap/features/levels/view/screens/level_selection_screen.dart';
import 'package:dont_tap/features/results/view/screens/game_over_screen.dart';
import 'package:dont_tap/features/results/view/screens/level_result_screen.dart';
import 'package:dont_tap/features/settings/view/screens/settings_screen.dart';
import 'package:dont_tap/features/shop/view/screens/shop_screen.dart';
import 'package:dont_tap/features/splash/splash_screen.dart';
import 'package:flutter/material.dart';

class Routes {
  static const String splash = "/";
  static const String homeScreen = "/homeScreen";
  static const String gameScreen = "/gameScreen";
  static const String gameOverScreen = "/gameOverScreen";
  static const String levelsScreen = "/levelsScreen";
  static const String levelResultScreen = "/levelResultScreen";
  static const String shopScreen = "/shopScreen";
  static const String settingsScreen = "/settingsScreen";
  static const String dailyChallengeScreen = "/dailyChallengeScreen";
  static const String achievementsScreen = "/achievementsScreen";
}

class AppRouter {
  static Route<dynamic> generatedRoute(RouteSettings settings) {
    switch (settings.name) {
      case Routes.splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());

      case Routes.homeScreen:
        return MaterialPageRoute(builder: (_) => const HomeScreen());

      case Routes.gameScreen:
        final args =
            settings.arguments as GameLaunchArgs? ??
            const GameLaunchArgs(mode: GameMode.endless);
        return MaterialPageRoute(builder: (_) => GameScreen(args: args));

      case Routes.gameOverScreen:
        final args = settings.arguments as GameOverArgs;
        return MaterialPageRoute(builder: (_) => GameOverScreen(args: args));

      case Routes.levelsScreen:
        return MaterialPageRoute(builder: (_) => const LevelSelectionScreen());

      case Routes.levelResultScreen:
        final args = settings.arguments as LevelResultArgs;
        return MaterialPageRoute(builder: (_) => LevelResultScreen(args: args));

      case Routes.shopScreen:
        return MaterialPageRoute(builder: (_) => const ShopScreen());

      case Routes.settingsScreen:
        return MaterialPageRoute(builder: (_) => const SettingsScreen());

      case Routes.dailyChallengeScreen:
        return MaterialPageRoute(builder: (_) => const DailyChallengeScreen());

      case Routes.achievementsScreen:
        return MaterialPageRoute(builder: (_) => const AchievementsScreen());

      default:
        return unDefinedRoute();
    }
  }

  static Route<dynamic> unDefinedRoute() {
    return MaterialPageRoute(
      builder: (_) => Scaffold(
        appBar: AppBar(title: const Text(AppStrings.noRouteFound)),
        body: const Center(child: Text(AppStrings.noRouteFound)),
      ),
    );
  }
}
