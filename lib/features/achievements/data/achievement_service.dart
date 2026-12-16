import 'package:dont_tap/core/services/sound_service.dart';
import 'package:dont_tap/data/storage/local/app_prefs.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

class Achievement extends Equatable {
  final String id;
  final String title;
  final String description;
  final int target;
  final int progress;
  final int rewardCoins;
  final bool isClaimed;

  const Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.target,
    required this.progress,
    required this.rewardCoins,
    required this.isClaimed,
  });

  bool get isUnlocked => progress >= target;

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        target,
        progress,
        rewardCoins,
        isClaimed,
      ];
}

class _AchievementTemplate {
  final String id;
  final String title;
  final String description;
  final int target;
  final int rewardCoins;

  const _AchievementTemplate({
    required this.id,
    required this.title,
    required this.description,
    required this.target,
    required this.rewardCoins,
  });
}

@singleton
class AchievementService {
  final AppPreferences _prefs;
  final SoundService _soundService;

  AchievementService(this._prefs, this._soundService);

  static const List<_AchievementTemplate> _templates = [
    _AchievementTemplate(
      id: 'ach_first_win',
      title: 'First Win',
      description: 'Complete your very first level.',
      target: 1,
      rewardCoins: 40,
    ),
    _AchievementTemplate(
      id: 'ach_speed_master',
      title: 'Speed Master',
      description: 'Win 50 rounds in total.',
      target: 50,
      rewardCoins: 100,
    ),
    _AchievementTemplate(
      id: 'ach_perfect_player',
      title: 'Perfect Player',
      description: 'Earn 3 stars (perfect) on 5 levels.',
      target: 5,
      rewardCoins: 150,
    ),
    _AchievementTemplate(
      id: 'ach_coin_collector',
      title: 'Coin Collector',
      description: 'Earn 1,000 total coins.',
      target: 1000,
      rewardCoins: 120,
    ),
    _AchievementTemplate(
      id: 'ach_survivor',
      title: 'Survivor',
      description: 'Reach round 15 in Endless Mode.',
      target: 15,
      rewardCoins: 140,
    ),
    _AchievementTemplate(
      id: 'ach_streak_master',
      title: 'Streak Master',
      description: 'Reach a 10x streak.',
      target: 10,
      rewardCoins: 125,
    ),
    _AchievementTemplate(
      id: 'ach_level_explorer',
      title: 'Level Explorer',
      description: 'Complete 25 different levels.',
      target: 25,
      rewardCoins: 250,
    ),
  ];

  List<Achievement> getAchievements() {
    final progressMap = _prefs.achievementsProgress;
    final claimedSet = _prefs.achievementsClaimed;

    return _templates.map((t) {
      int rawProgress = progressMap[t.id] ?? 0;
      // Sync derived metrics automatically
      if (t.id == 'ach_coin_collector') {
        rawProgress = _prefs.totalCoinsEarned;
      } else if (t.id == 'ach_speed_master') {
        rawProgress = _prefs.totalRoundsWon;
      } else if (t.id == 'ach_perfect_player') {
        rawProgress = _prefs.totalPerfectLevels;
      } else if (t.id == 'ach_level_explorer' || t.id == 'ach_first_win') {
        final completedCount = _prefs.completedLevels.length;
        if (completedCount > rawProgress) rawProgress = completedCount;
      }

      return Achievement(
        id: t.id,
        title: t.title,
        description: t.description,
        target: t.target,
        progress: rawProgress.clamp(0, t.target),
        rewardCoins: t.rewardCoins,
        isClaimed: claimedSet.contains(t.id),
      );
    }).toList();
  }

  Future<void> recordRoundMetrics({
    required int streak,
    required int endlessRound,
  }) async {
    await _prefs.setAchievementProgress('ach_streak_master', streak);
    if (endlessRound > 0) {
      await _prefs.setAchievementProgress('ach_survivor', endlessRound);
    }
  }

  Future<int> claimAchievement(String id) async {
    if (_prefs.achievementsClaimed.contains(id)) return 0;
    final list = getAchievements();
    final ach = list.where((a) => a.id == id).firstOrNull;
    if (ach == null || !ach.isUnlocked) return 0;

    await _prefs.markAchievementClaimed(id);
    await _prefs.addCoins(ach.rewardCoins);
    await _soundService.playSound(GameSoundType.coin);
    await _soundService.vibrateSuccess();
    return ach.rewardCoins;
  }
}
