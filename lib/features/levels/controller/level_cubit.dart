import 'package:dont_tap/data/storage/local/app_prefs.dart';
import 'package:dont_tap/features/game/domain/engine/level_catalog.dart';
import 'package:dont_tap/features/game/domain/entities/level_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'level_state.dart';

@injectable
class LevelCubit extends Cubit<LevelState> {
  final AppPreferences _prefs;

  LevelCubit(this._prefs) : super(LevelInitial());

  static LevelCubit get(BuildContext context) => context.read<LevelCubit>();

  List<LevelConfig> get levels => LevelCatalog.levels;

  int get unlockedLevel => _prefs.unlockedLevel;
  Set<int> get completedLevels => _prefs.completedLevels;
  Map<int, int> get levelStars => _prefs.levelStars;
  Map<int, int> get levelBestScores => _prefs.levelBestScores;

  bool isUnlocked(int levelNumber) => levelNumber <= unlockedLevel;
  bool isCompleted(int levelNumber) => completedLevels.contains(levelNumber);
  int starsFor(int levelNumber) => levelStars[levelNumber] ?? 0;
  int bestScoreFor(int levelNumber) => levelBestScores[levelNumber] ?? 0;

  int get totalStarsEarned =>
      levelStars.values.fold<int>(0, (sum, stars) => sum + stars);

  int get maxTotalStars => levels.length * 3;

  void refresh() {
    emit(LevelLoaded());
  }
}
