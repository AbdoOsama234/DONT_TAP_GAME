import 'dart:math';

import 'package:dont_tap/core/services/sensor_service.dart';

import '../entities/challenge.dart';
import '../entities/economy_config.dart';
import '../entities/game_enums.dart';
import '../entities/level_config.dart';
import 'challenge_generator.dart';
import 'challenge_validator.dart';
import 'level_catalog.dart';

class GameSessionSnapshot {
  final GameMode mode;
  final LevelConfig? levelConfig;
  final int round;
  final int score;
  final int streak;
  final int coinsEarned;
  final int difficulty;
  final Challenge currentChallenge;
  final ChallengeProgress progress;
  final bool isGameOver;
  final bool isLevelCompleted;
  final bool usedExtraChance;
  final int starsEarned;
  final String? feedbackMessage;

  const GameSessionSnapshot({
    required this.mode,
    this.levelConfig,
    required this.round,
    required this.score,
    required this.streak,
    required this.coinsEarned,
    required this.difficulty,
    required this.currentChallenge,
    required this.progress,
    required this.isGameOver,
    required this.isLevelCompleted,
    required this.usedExtraChance,
    required this.starsEarned,
    this.feedbackMessage,
  });
}

class GameEngine {
  ChallengeGenerator _generator;
  final ChallengeValidator _validator;

  GameMode _mode = GameMode.endless;
  LevelConfig? _levelConfig;
  int _round = 1;
  int _score = 0;
  int _streak = 0;
  int _coinsEarned = 0;
  int _totalRemainingTimeRatioSum = 0;
  bool _isGameOver = false;
  bool _isLevelCompleted = false;
  bool _usedExtraChance = false;
  Challenge? _currentChallenge;
  ChallengeProgress _progress = const ChallengeProgress();
  String? _lastFeedback;

  GameEngine({ChallengeGenerator? generator, ChallengeValidator? validator})
    : _generator = generator ?? ChallengeGenerator(),
      _validator = validator ?? const ChallengeValidator();

  GameSessionSnapshot startSession({
    required GameMode mode,
    int? levelNumber,
    DateTime? dailyDate,
    Random? customRandom,
  }) {
    if (customRandom != null) {
      _generator = ChallengeGenerator(random: customRandom);
    } else if (mode == GameMode.daily) {
      final d = dailyDate ?? DateTime.now();
      final seed = d.year * 10000 + d.month * 100 + d.day;
      _generator = ChallengeGenerator(random: Random(seed));
    }

    _mode = mode;
    _round = 1;
    _score = 0;
    _streak = 0;
    _coinsEarned = 0;
    _totalRemainingTimeRatioSum = 0;
    _isGameOver = false;
    _isLevelCompleted = false;
    _usedExtraChance = false;
    _lastFeedback = null;

    if (mode == GameMode.level) {
      _levelConfig = LevelCatalog.getLevel(levelNumber ?? 1);
    } else if (mode == GameMode.daily) {
      _levelConfig = LevelCatalog.dailyChallengeConfig(
        dailyDate ?? DateTime.now(),
      );
    } else {
      _levelConfig = null;
    }

    _generateNextChallenge();
    return snapshot;
  }

  int get currentDifficulty {
    if (_levelConfig != null) {
      final bump = (_round - 1) ~/ 4;
      return (_levelConfig!.difficulty + bump).clamp(1, 10);
    }
    return (1 + ((_round - 1) ~/ 3)).clamp(1, 10);
  }

  void _generateNextChallenge() {
    _progress = const ChallengeProgress();
    _currentChallenge = _generator.generate(
      round: _round,
      difficulty: currentDifficulty,
      allowedTypes: _levelConfig?.allowedTypes,
      availableColors: _levelConfig?.availableColors ?? GameButtonColor.values,
    );
  }

  Challenge skipCurrentChallenge() {
    _generateNextChallenge();
    return _currentChallenge!;
  }

  GameSessionSnapshot get snapshot {
    return GameSessionSnapshot(
      mode: _mode,
      levelConfig: _levelConfig,
      round: _round,
      score: _score,
      streak: _streak,
      coinsEarned: _coinsEarned,
      difficulty: currentDifficulty,
      currentChallenge: _currentChallenge!,
      progress: _progress,
      isGameOver: _isGameOver,
      isLevelCompleted: _isLevelCompleted,
      usedExtraChance: _usedExtraChance,
      starsEarned: _calculateStars(),
      feedbackMessage: _lastFeedback,
    );
  }

  int _calculateStars() {
    if (!_isLevelCompleted || _levelConfig == null) return 0;
    final avgPercent =
        _totalRemainingTimeRatioSum / _levelConfig!.requiredRounds;
    if (avgPercent >= 45 && !_usedExtraChance) return 3;
    if (avgPercent >= 25) return 2;
    return 1;
  }

  ValidationResult handleButtonTap(
    GameButtonColor color, {
    required int remainingMs,
  }) {
    if (_isGameOver || _isLevelCompleted || _currentChallenge == null) {
      return ValidationResult(
        outcome: RoundOutcome.inProgress,
        progress: _progress,
      );
    }

    final result = _validator.validateButtonTap(
      challenge: _currentChallenge!,
      tappedColor: color,
      progress: _progress,
    );
    return _applyValidationResult(result, remainingMs: remainingMs);
  }

  ValidationResult handleScreenTouch({required int remainingMs}) {
    if (_isGameOver || _isLevelCompleted || _currentChallenge == null) {
      return ValidationResult(
        outcome: RoundOutcome.inProgress,
        progress: _progress,
      );
    }

    final result = _validator.validateScreenTouch(
      challenge: _currentChallenge!,
      progress: _progress,
    );
    return _applyValidationResult(result, remainingMs: remainingMs);
  }

  ValidationResult handleSensorAction(
    GameSensorAction action, {
    required int remainingMs,
  }) {
    if (_isGameOver || _isLevelCompleted || _currentChallenge == null) {
      return ValidationResult(
        outcome: RoundOutcome.inProgress,
        progress: _progress,
      );
    }

    final result = _validator.validateSensorAction(
      challenge: _currentChallenge!,
      action: action,
      progress: _progress,
    );
    return _applyValidationResult(result, remainingMs: remainingMs);
  }

  ValidationResult handleTimeout() {
    if (_isGameOver || _isLevelCompleted || _currentChallenge == null) {
      return ValidationResult(
        outcome: RoundOutcome.inProgress,
        progress: _progress,
      );
    }

    final result = _validator.validateTimeout(
      challenge: _currentChallenge!,
      progress: _progress,
    );
    return _applyValidationResult(result, remainingMs: 0);
  }

  ValidationResult _applyValidationResult(
    ValidationResult result, {
    required int remainingMs,
  }) {
    _progress = result.progress;
    _lastFeedback = result.feedbackMessage;

    if (result.outcome == RoundOutcome.success) {
      _streak++;
      final challenge = _currentChallenge!;
      final speedRatio = challenge.timeLimitMs > 0
          ? (remainingMs / challenge.timeLimitMs).clamp(0.0, 1.0)
          : 0.0;
      final speedBonus = challenge.succeedsOnTimeout
          ? 5
          : (speedRatio * 10).round();
      final streakBonus = (_streak - 1).clamp(0, 5) * 2;
      _score += challenge.scoreReward + speedBonus + streakBonus;
      _coinsEarned += EconomyConfig.roundSuccessCoins +
          (_streak > 0 && _streak % EconomyConfig.streakMilestoneInterval == 0
              ? EconomyConfig.streakMilestoneBonus
              : 0);
      _totalRemainingTimeRatioSum += (speedRatio * 100).round();

      if (_levelConfig != null &&
          _round >= _levelConfig!.requiredRounds &&
          _score >= _levelConfig!.targetScore) {
        _isLevelCompleted = true;
        _coinsEarned += _levelConfig!.coinReward;
        if (_calculateStars() == 3) {
          _coinsEarned += EconomyConfig.perfectLevelBonusCoins;
        }
      }
    } else if (result.outcome == RoundOutcome.failure) {
      _streak = 0;
      _isGameOver = true;
    }

    return result;
  }

  GameSessionSnapshot advanceToNextRound() {
    if (!_isGameOver && !_isLevelCompleted) {
      _round++;
      _generateNextChallenge();
    }
    return snapshot;
  }

  GameSessionSnapshot continueWithExtraChance() {
    if (!_usedExtraChance) {
      _usedExtraChance = true;
      _isGameOver = false;
      _lastFeedback = 'Extra chance!';
      _generateNextChallenge();
    }
    return snapshot;
  }

  /// Used by Shield power-up to absorb one mistake without ending the run.
  void absorbMistakeWithShield() {
    _isGameOver = false;
    _lastFeedback = 'Shield protected you!';
  }
}
