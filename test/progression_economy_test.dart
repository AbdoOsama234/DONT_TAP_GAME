import 'package:dont_tap/core/services/sound_service.dart';
import 'package:dont_tap/data/storage/local/app_prefs.dart';
import 'package:dont_tap/features/achievements/data/achievement_service.dart';
import 'package:dont_tap/features/daily_challenge/data/daily_mission_service.dart';
import 'package:dont_tap/features/game/domain/engine/level_catalog.dart';
import 'package:dont_tap/features/game/domain/entities/economy_config.dart';
import 'package:dont_tap/features/game/domain/entities/game_enums.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('50-Level Progression, Power-Ups, Missions & Achievements', () {
    late AppPreferences prefs;
    late SoundService soundService;
    late DailyMissionService missionService;
    late AchievementService achievementService;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final sp = await SharedPreferences.getInstance();
      prefs = AppPreferences(sp);
      await prefs.setSoundEnabled(false);
      soundService = SoundService(prefs);
      missionService = DailyMissionService(prefs, soundService);
      achievementService = AchievementService(prefs, soundService);
    });

    test('LevelCatalog has 50 levels across 5 zones', () {
      expect(LevelCatalog.levels.length, 50);
      expect(LevelCatalog.getLevel(1).zone, LevelZone.beginner);
      expect(LevelCatalog.getLevel(11).zone, LevelZone.speed);
      expect(LevelCatalog.getLevel(21).zone, LevelZone.brain);
      expect(LevelCatalog.getLevel(31).zone, LevelZone.chaos);
      expect(LevelCatalog.getLevel(41).zone, LevelZone.expert);
      expect(LevelCatalog.getLevel(50).zone, LevelZone.expert);
    });

    test('Power-up inventory supports add, consume, and prevents negative', () async {
      expect(prefs.getPowerUpCount(PowerUpType.shield.id), 0);
      expect(await prefs.consumePowerUp(PowerUpType.shield.id), isFalse);

      await prefs.addPowerUp(PowerUpType.shield.id, 2);
      expect(prefs.getPowerUpCount(PowerUpType.shield.id), 2);
      expect(await prefs.consumePowerUp(PowerUpType.shield.id), isTrue);
      expect(prefs.getPowerUpCount(PowerUpType.shield.id), 1);
    });

    test('Daily missions track progress and prevent duplicate claims', () async {
      for (int i = 0; i < 10; i++) {
        await missionService.recordRoundWin(currentStreak: 5, currentScore: 160);
      }
      final missions = await missionService.getMissions();
      final roundsMission = missions.firstWhere((m) => m.id == 'm_rounds_10');
      expect(roundsMission.isCompleted, isTrue);

      final firstClaim = await missionService.claimMissionReward('m_rounds_10');
      expect(firstClaim, roundsMission.rewardCoins);

      // Duplicate claim returns 0
      final secondClaim = await missionService.claimMissionReward('m_rounds_10');
      expect(secondClaim, 0);
    });

    test('Achievements unlock and prevent duplicate claims', () async {
      await prefs.markLevelCompleted(1);
      final list = achievementService.getAchievements();
      final firstWin = list.firstWhere((a) => a.id == 'ach_first_win');
      expect(firstWin.isUnlocked, isTrue);

      final reward = await achievementService.claimAchievement('ach_first_win');
      expect(reward, firstWin.rewardCoins);

      final duplicate = await achievementService.claimAchievement('ach_first_win');
      expect(duplicate, 0);
    });
  });
}
