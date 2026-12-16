import 'package:dont_tap/core/services/sound_service.dart';
import 'package:dont_tap/data/storage/local/app_prefs.dart';
import 'package:dont_tap/features/daily_challenge/controller/daily_challenge_cubit.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';

class DailyMission extends Equatable {
  final String id;
  final String title;
  final String description;
  final int target;
  final int progress;
  final int rewardCoins;
  final bool isClaimed;

  const DailyMission({
    required this.id,
    required this.title,
    required this.description,
    required this.target,
    required this.progress,
    required this.rewardCoins,
    required this.isClaimed,
  });

  bool get isCompleted => progress >= target;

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

class _MissionTemplate {
  final String id;
  final String title;
  final String description;
  final int target;
  final int rewardCoins;

  const _MissionTemplate({
    required this.id,
    required this.title,
    required this.description,
    required this.target,
    required this.rewardCoins,
  });
}

@singleton
class DailyMissionService {
  final AppPreferences _prefs;
  final SoundService _soundService;

  DailyMissionService(this._prefs, this._soundService);

  static const List<_MissionTemplate> _templates = [
    _MissionTemplate(
      id: 'm_rounds_10',
      title: 'Quick Reflexes',
      description: 'Complete 10 rounds today.',
      target: 10,
      rewardCoins: 40,
    ),
    _MissionTemplate(
      id: 'm_streak_5',
      title: 'On Fire',
      description: 'Reach a 5x streak in any mode.',
      target: 5,
      rewardCoins: 50,
    ),
    _MissionTemplate(
      id: 'm_levels_3',
      title: 'Level Climber',
      description: 'Complete 3 levels today.',
      target: 3,
      rewardCoins: 75,
    ),
    _MissionTemplate(
      id: 'm_no_powerup_win',
      title: 'Pure Skill',
      description: 'Complete a level without using a power-up.',
      target: 1,
      rewardCoins: 60,
    ),
    _MissionTemplate(
      id: 'm_score_150',
      title: 'Score Hunter',
      description: 'Reach a score of 150 in a single run.',
      target: 150,
      rewardCoins: 55,
    ),
  ];

  Future<void> _ensureToday() async {
    final today = DailyChallengeCubit.dateKeyFor(DateTime.now());
    if (_prefs.dailyMissionsDate != today) {
      await _prefs.resetDailyMissions(today);
    }
  }

  Future<List<DailyMission>> getMissions() async {
    await _ensureToday();
    final progressMap = _prefs.dailyMissionsProgress;
    final claimedSet = _prefs.dailyMissionsClaimed;

    return _templates.map((t) {
      final current = (progressMap[t.id] ?? 0).clamp(0, t.target);
      return DailyMission(
        id: t.id,
        title: t.title,
        description: t.description,
        target: t.target,
        progress: current,
        rewardCoins: t.rewardCoins,
        isClaimed: claimedSet.contains(t.id),
      );
    }).toList();
  }

  Future<void> recordRoundWin({
    required int currentStreak,
    required int currentScore,
  }) async {
    await _ensureToday();
    final progressMap = _prefs.dailyMissionsProgress;
    progressMap['m_rounds_10'] = (progressMap['m_rounds_10'] ?? 0) + 1;
    if (currentStreak > (progressMap['m_streak_5'] ?? 0)) {
      progressMap['m_streak_5'] = currentStreak;
    }
    if (currentScore > (progressMap['m_score_150'] ?? 0)) {
      progressMap['m_score_150'] = currentScore;
    }
    await _prefs.setDailyMissionsProgress(progressMap);
  }

  Future<void> recordLevelComplete({required bool usedPowerUp}) async {
    await _ensureToday();
    final progressMap = _prefs.dailyMissionsProgress;
    progressMap['m_levels_3'] = (progressMap['m_levels_3'] ?? 0) + 1;
    if (!usedPowerUp) {
      progressMap['m_no_powerup_win'] =
          (progressMap['m_no_powerup_win'] ?? 0) + 1;
    }
    await _prefs.setDailyMissionsProgress(progressMap);
  }

  Future<int> claimMissionReward(String missionId) async {
    await _ensureToday();
    if (_prefs.dailyMissionsClaimed.contains(missionId)) return 0;
    final template = _templates.where((t) => t.id == missionId).firstOrNull;
    if (template == null) return 0;
    final progress = _prefs.dailyMissionsProgress[missionId] ?? 0;
    if (progress < template.target) return 0;

    await _prefs.markDailyMissionClaimed(missionId);
    await _prefs.addCoins(template.rewardCoins);
    await _soundService.playSound(GameSoundType.coin);
    await _soundService.vibrateSuccess();
    return template.rewardCoins;
  }
}
