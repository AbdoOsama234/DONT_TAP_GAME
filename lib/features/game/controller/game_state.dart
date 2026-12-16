import 'package:dont_tap/features/game/domain/engine/challenge_validator.dart';
import 'package:dont_tap/features/game/domain/entities/challenge.dart';
import 'package:dont_tap/features/game/domain/entities/game_enums.dart';
import 'package:dont_tap/features/game/domain/entities/level_config.dart';

abstract class GameState {}

class GameInitial extends GameState {}

class GameMemorizingPhase extends GameState {
  final Challenge challenge;
  final int activeSequenceIndex;
  final GameButtonColor? highlightedColor;

  GameMemorizingPhase({
    required this.challenge,
    required this.activeSequenceIndex,
    required this.highlightedColor,
  });
}

class GameRoundActive extends GameState {
  final GameMode mode;
  final LevelConfig? levelConfig;
  final Challenge challenge;
  final ChallengeProgress progress;
  final int round;
  final int score;
  final int streak;
  final int difficulty;
  final bool sensorUnavailable;
  final bool hasShield;
  final bool isTimeFrozen;
  final String? activeHint;

  GameRoundActive({
    required this.mode,
    this.levelConfig,
    required this.challenge,
    required this.progress,
    required this.round,
    required this.score,
    required this.streak,
    required this.difficulty,
    required this.sensorUnavailable,
    this.hasShield = false,
    this.isTimeFrozen = false,
    this.activeHint,
  });
}

class GamePowerUpNotice extends GameState {
  final String message;
  final bool isError;
  GamePowerUpNotice({required this.message, this.isError = false});
}

class GamePausedState extends GameState {
  final int round;
  final int score;

  GamePausedState({required this.round, required this.score});
}

class GameRoundFeedback extends GameState {
  final bool isSuccess;
  final String message;
  final Challenge challenge;
  final int round;
  final int score;
  final int streak;
  final GameButtonColor? tappedColor;

  GameRoundFeedback({
    required this.isSuccess,
    required this.message,
    required this.challenge,
    required this.round,
    required this.score,
    required this.streak,
    this.tappedColor,
  });
}

class GameOverState extends GameState {
  final GameMode mode;
  final int finalScore;
  final int bestScore;
  final int coinsEarned;
  final int roundReached;
  final int? levelNumber;
  final bool canUseExtraChance;
  final String reason;

  GameOverState({
    required this.mode,
    required this.finalScore,
    required this.bestScore,
    required this.coinsEarned,
    required this.roundReached,
    this.levelNumber,
    required this.canUseExtraChance,
    required this.reason,
  });
}

class GameLevelCompletedState extends GameState {
  final GameMode mode;
  final LevelConfig levelConfig;
  final int finalScore;
  final int starsEarned;
  final int coinsEarned;
  final bool hasNextLevel;

  GameLevelCompletedState({
    required this.mode,
    required this.levelConfig,
    required this.finalScore,
    required this.starsEarned,
    required this.coinsEarned,
    required this.hasNextLevel,
  });
}
