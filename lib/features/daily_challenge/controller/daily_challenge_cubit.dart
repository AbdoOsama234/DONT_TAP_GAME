import 'package:dont_tap/core/services/sound_service.dart';
import 'package:dont_tap/data/storage/local/app_prefs.dart';
import 'package:dont_tap/features/game/domain/engine/level_catalog.dart';
import 'package:dont_tap/features/game/domain/entities/level_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'daily_challenge_state.dart';

@injectable
class DailyChallengeCubit extends Cubit<DailyChallengeState> {
  final AppPreferences _prefs;
  final SoundService _soundService;

  DailyChallengeCubit(this._prefs, this._soundService)
    : super(DailyChallengeInitial());

  static DailyChallengeCubit get(BuildContext context) =>
      context.read<DailyChallengeCubit>();

  static String dateKeyFor(DateTime date) {
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '${date.year}-$m-$d';
  }

  String get todayKey => dateKeyFor(DateTime.now());
  LevelConfig get todayConfig =>
      LevelCatalog.dailyChallengeConfig(DateTime.now());

  bool get isCompletedToday => _prefs.dailyCompletedDate == todayKey;
  bool get isRewardClaimedToday => _prefs.dailyClaimedDate == todayKey;
  int get streak => _prefs.dailyStreak;
  int get totalCoins => _prefs.coins;

  /// Daily bonus chest reward scales gently with streak.
  int get dailyBonusCoins => 60 + (streak.clamp(0, 7) * 10);

  void refresh() {
    emit(DailyChallengeLoaded());
  }

  Future<void> claimDailyReward() async {
    if (!isCompletedToday || isRewardClaimedToday) return;
    final reward = dailyBonusCoins;
    await _prefs.addCoins(reward);
    await _prefs.setDailyClaimedDate(todayKey);
    await _soundService.playSound(GameSoundType.coin);
    await _soundService.vibrateSuccess();
    emit(DailyRewardClaimed(rewardCoins: reward));
  }
}
