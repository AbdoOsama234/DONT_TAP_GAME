import 'dart:async';

import 'package:dont_tap/core/services/monetization_service.dart';
import 'package:dont_tap/core/services/sensor_service.dart';
import 'package:dont_tap/core/services/sound_service.dart';
import 'package:dont_tap/data/storage/local/app_prefs.dart';
import 'package:dont_tap/features/achievements/data/achievement_service.dart';
import 'package:dont_tap/features/daily_challenge/controller/daily_challenge_cubit.dart';
import 'package:dont_tap/features/daily_challenge/data/daily_mission_service.dart';
import 'package:dont_tap/features/game/domain/engine/challenge_validator.dart';
import 'package:dont_tap/features/game/domain/engine/game_engine.dart';
import 'package:dont_tap/features/game/domain/engine/level_catalog.dart';
import 'package:dont_tap/features/game/domain/entities/economy_config.dart';
import 'package:dont_tap/features/game/domain/entities/game_enums.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'game_state.dart';

@injectable
class GameCubit extends Cubit<GameState> {
  final AppPreferences _prefs;
  final SoundService _soundService;
  final SensorService _sensorService;
  final MonetizationService _monetizationService;
  final DailyMissionService _missionService;
  final AchievementService _achievementService;
  final GameEngine _engine = GameEngine();

  GameCubit(
    this._prefs,
    this._soundService,
    this._sensorService,
    this._monetizationService,
    this._missionService,
    this._achievementService,
  ) : super(GameInitial());

  static GameCubit get(BuildContext context) => context.read<GameCubit>();

  final ValueNotifier<int> remainingMsNotifier = ValueNotifier<int>(0);

  Timer? _roundTimer;
  Timer? _transitionTimer;
  Timer? _memorizeTimer;
  Timer? _freezeTimer;
  StreamSubscription<GameSensorAction>? _sensorSubscription;

  bool _isPaused = false;
  bool _isResolvingRound = false;
  bool _isMemorizing = false;
  bool _sensorUnavailable = false;
  bool _hasShield = false;
  bool _isTimeFrozen = false;
  bool _powerUpUsedThisRound = false;
  bool _powerUpUsedThisSession = false;
  String? _activeHint;
  int _remainingMs = 0;
  int _totalMs = 1;
  int _lastTickSecond = -1;
  int _persistedCoinsForSession = 0;

  int get totalMs => _totalMs;
  int get coins => _prefs.coins;
  bool get hasShield => _hasShield;
  bool get isTimeFrozen => _isTimeFrozen;
  String? get activeHint => _activeHint;
  int powerUpCount(PowerUpType type) => _prefs.getPowerUpCount(type.id);
  String get selectedSkin => _prefs.selectedSkin;
  String get selectedTheme => _prefs.selectedTheme;
  String get selectedEffect => _prefs.selectedEffect;
  int get bestScore => _prefs.bestScore;
  bool get isPaused => _isPaused;
  bool get isMemorizing => _isMemorizing;
  GameSessionSnapshot get snapshot => _engine.snapshot;

  void startGame({required GameMode mode, int? levelNumber}) {
    _cancelAllTimersAndSensors();
    _isPaused = false;
    _isResolvingRound = false;
    _hasShield = false;
    _isTimeFrozen = false;
    _powerUpUsedThisRound = false;
    _powerUpUsedThisSession = false;
    _activeHint = null;
    _persistedCoinsForSession = 0;

    _engine.startSession(mode: mode, levelNumber: levelNumber);
    _beginCurrentChallenge();
  }

  void restartGame() {
    final snap = _engine.snapshot;
    startGame(mode: snap.mode, levelNumber: snap.levelConfig?.levelNumber);
  }

  void _beginCurrentChallenge() {
    _cancelAllTimersAndSensors();
    _isResolvingRound = false;
    _sensorUnavailable = false;
    _isTimeFrozen = false;
    _powerUpUsedThisRound = false;
    _activeHint = null;
    final snap = _engine.snapshot;
    final challenge = snap.currentChallenge;

    _totalMs = challenge.timeLimitMs;
    _remainingMs = challenge.timeLimitMs;
    _lastTickSecond = (_remainingMs / 1000).ceil();
    remainingMsNotifier.value = _remainingMs;

    if (challenge.hasMemorizePhase) {
      _startMemorizePhase(snap);
    } else {
      _activatePlayableRound(snap);
    }
  }

  void _startMemorizePhase(GameSessionSnapshot snap) {
    _isMemorizing = true;
    final seq = snap.currentChallenge.sequence;
    int step = 0;

    emit(
      GameMemorizingPhase(
        challenge: snap.currentChallenge,
        activeSequenceIndex: 0,
        highlightedColor: seq.isNotEmpty ? seq[0] : null,
      ),
    );
    _soundService.playSound(GameSoundType.tick);

    _memorizeTimer = Timer.periodic(const Duration(milliseconds: 620), (timer) {
      if (_isPaused || isClosed) return;
      step++;
      if (step < seq.length) {
        _soundService.playSound(GameSoundType.tick);
        emit(
          GameMemorizingPhase(
            challenge: snap.currentChallenge,
            activeSequenceIndex: step,
            highlightedColor: seq[step],
          ),
        );
      } else {
        timer.cancel();
        _isMemorizing = false;
        _activatePlayableRound(_engine.snapshot);
      }
    });
  }

  void _emitRoundActive() {
    final snap = _engine.snapshot;
    emit(
      GameRoundActive(
        mode: snap.mode,
        levelConfig: snap.levelConfig,
        challenge: snap.currentChallenge,
        progress: snap.progress,
        round: snap.round,
        score: snap.score,
        streak: snap.streak,
        difficulty: snap.difficulty,
        sensorUnavailable: _sensorUnavailable,
        hasShield: _hasShield,
        isTimeFrozen: _isTimeFrozen,
        activeHint: _activeHint,
      ),
    );
  }

  void _activatePlayableRound(GameSessionSnapshot snap) {
    _isMemorizing = false;

    if (snap.currentChallenge.isSensorChallenge) {
      _subscribeSensor();
    }

    _emitRoundActive();
    _startCountdownTimer();
  }

  void _subscribeSensor() {
    try {
      _sensorSubscription = _sensorService.startListening().listen(
        (action) {
          if (_isPaused || _isResolvingRound || _isMemorizing) return;
          final result = _engine.handleSensorAction(
            action,
            remainingMs: _remainingMs,
          );
          _processValidationResult(result);
        },
        onError: (_) {
          _markSensorUnavailable();
        },
      );
      if (!_sensorService.isSupported) {
        _markSensorUnavailable();
      }
    } catch (_) {
      _markSensorUnavailable();
    }
  }

  void _markSensorUnavailable() {
    _sensorUnavailable = true;
    final snap = _engine.snapshot;
    if (!isClosed && !_isResolvingRound && !_isPaused) {
      emit(
        GameRoundActive(
          mode: snap.mode,
          levelConfig: snap.levelConfig,
          challenge: snap.currentChallenge,
          progress: snap.progress,
          round: snap.round,
          score: snap.score,
          streak: snap.streak,
          difficulty: snap.difficulty,
          sensorUnavailable: true,
        ),
      );
    }
  }

  void _startCountdownTimer() {
    _roundTimer?.cancel();
    const stepMs = 50;
    _roundTimer = Timer.periodic(const Duration(milliseconds: stepMs), (timer) {
      if (_isPaused || _isResolvingRound || _isTimeFrozen || isClosed) return;
      _remainingMs = (_remainingMs - stepMs).clamp(0, _totalMs);
      remainingMsNotifier.value = _remainingMs;

      final currentSec = (_remainingMs / 1000).ceil();
      if (_remainingMs > 0 &&
          currentSec != _lastTickSecond &&
          currentSec <= 2) {
        _lastTickSecond = currentSec;
        _soundService.playSound(GameSoundType.tick);
      }

      if (_remainingMs <= 0) {
        timer.cancel();
        final result = _engine.handleTimeout();
        _processValidationResult(result);
      }
    });
  }

  void onColorButtonTap(GameButtonColor color) {
    if (_isPaused || _isResolvingRound || _isMemorizing) return;
    _soundService
      ..playSound(GameSoundType.tap)
      ..vibrateLight();

    final result = _engine.handleButtonTap(color, remainingMs: _remainingMs);
    _processValidationResult(result, tappedColor: color);
  }

  void onBackgroundScreenTap() {
    if (_isPaused || _isResolvingRound || _isMemorizing) return;
    final result = _engine.handleScreenTouch(remainingMs: _remainingMs);
    if (result.outcome == RoundOutcome.failure) {
      _processValidationResult(result);
    }
  }

  void triggerFallbackSensorAction(GameSensorAction action) {
    if (_isPaused || _isResolvingRound || _isMemorizing) return;
    _soundService.playSound(GameSoundType.tap);
    final result = _engine.handleSensorAction(
      action,
      remainingMs: _remainingMs,
    );
    _processValidationResult(result);
  }

  void _processValidationResult(
    ValidationResult result, {
    GameButtonColor? tappedColor,
  }) {
    if (result.outcome == RoundOutcome.inProgress) {
      _emitRoundActive();
      return;
    }

    final snap = _engine.snapshot;
    final isSuccess = result.outcome == RoundOutcome.success;

    if (!isSuccess && _hasShield) {
      _hasShield = false;
      _engine.absorbMistakeWithShield();
      _soundService
        ..playSound(GameSoundType.tick)
        ..vibrateLight();
      _emitRoundActive();
      return;
    }

    _isResolvingRound = true;
    _cancelAllTimersAndSensors();

    if (isSuccess) {
      _prefs.incrementRoundsWon();
      _missionService.recordRoundWin(
        currentStreak: snap.streak,
        currentScore: snap.score,
      );
      _achievementService.recordRoundMetrics(
        streak: snap.streak,
        endlessRound: snap.mode == GameMode.endless ? snap.round : 0,
      );
      _soundService
        ..playSound(
          snap.isLevelCompleted
              ? GameSoundType.levelComplete
              : GameSoundType.success,
        )
        ..vibrateSuccess();
    } else {
      _soundService
        ..playSound(GameSoundType.error)
        ..vibrateError();
    }

    emit(
      GameRoundFeedback(
        isSuccess: isSuccess,
        message: result.feedbackMessage ?? (isSuccess ? 'Great!' : 'Oops!'),
        challenge: snap.currentChallenge,
        round: snap.round,
        score: snap.score,
        streak: snap.streak,
        tappedColor: tappedColor,
      ),
    );

    _transitionTimer = Timer(
      Duration(milliseconds: isSuccess ? 440 : 620),
      () async {
        if (isClosed) return;
        if (isSuccess) {
          if (snap.isLevelCompleted) {
            await _persistLevelOrDailySuccess(snap);
            if (!isClosed) {
              final hasNext =
                  snap.mode == GameMode.level &&
                  (snap.levelConfig?.levelNumber ?? 0) <
                      LevelCatalog.levels.length;
              emit(
                GameLevelCompletedState(
                  mode: snap.mode,
                  levelConfig: snap.levelConfig!,
                  finalScore: snap.score,
                  starsEarned: snap.starsEarned,
                  coinsEarned: snap.coinsEarned,
                  hasNextLevel: hasNext,
                ),
              );
            }
          } else {
            _engine.advanceToNextRound();
            _beginCurrentChallenge();
          }
        } else {
          await _persistGameOver(snap);
          if (!isClosed) {
            emit(
              GameOverState(
                mode: snap.mode,
                finalScore: snap.score,
                bestScore: _prefs.bestScore,
                coinsEarned: snap.coinsEarned,
                roundReached: snap.round,
                levelNumber: snap.levelConfig?.levelNumber,
                canUseExtraChance: !snap.usedExtraChance,
                reason: result.feedbackMessage ?? 'Wrong move!',
              ),
            );
          }
        }
      },
    );
  }

  Future<void> _creditDeltaCoins(int totalCoinsEarned) async {
    final delta = totalCoinsEarned - _persistedCoinsForSession;
    if (delta > 0) {
      _persistedCoinsForSession = totalCoinsEarned;
      await _prefs.addCoins(delta);
    }
  }

  Future<void> _persistGameOver(GameSessionSnapshot snap) async {
    _monetizationService.recordCompletedGame();
    if (snap.mode == GameMode.endless) {
      await _prefs.setBestScore(snap.score);
    }
    await _creditDeltaCoins(snap.coinsEarned);
  }

  Future<void> _persistLevelOrDailySuccess(GameSessionSnapshot snap) async {
    _monetizationService.recordCompletedGame();
    await _creditDeltaCoins(snap.coinsEarned);

    if (snap.mode == GameMode.level && snap.levelConfig != null) {
      final levelNum = snap.levelConfig!.levelNumber;
      await _prefs.markLevelCompleted(levelNum);
      await _prefs.setLevelStars(levelNum, snap.starsEarned);
      await _prefs.setLevelBestScore(levelNum, snap.score);
      if (snap.starsEarned == 3) {
        await _prefs.incrementPerfectLevels();
      }
      await _missionService.recordLevelComplete(
        usedPowerUp: _powerUpUsedThisSession,
      );
      if (levelNum < LevelCatalog.levels.length) {
        await _prefs.setUnlockedLevel(levelNum + 1);
      }
    } else if (snap.mode == GameMode.daily) {
      final today = DateTime.now();
      final todayKey = DailyChallengeCubit.dateKeyFor(today);
      final yesterdayKey = DailyChallengeCubit.dateKeyFor(
        today.subtract(const Duration(days: 1)),
      );
      if (_prefs.dailyCompletedDate != todayKey) {
        final nextStreak = _prefs.dailyCompletedDate == yesterdayKey
            ? _prefs.dailyStreak + 1
            : 1;
        await _prefs.setDailyStreak(nextStreak);
        await _prefs.setDailyCompletedDate(todayKey);
      }
    }
  }

  Future<bool> useExtraChance() async {
    final adResult = await _monetizationService.showRewardedAd(
      placement: 'extra_chance',
    );
    if (!adResult.success) return false;

    _engine.continueWithExtraChance();
    _beginCurrentChallenge();
    return true;
  }

  void pauseGame() {
    if (_isPaused || _isResolvingRound) return;
    _isPaused = true;
    _roundTimer?.cancel();
    _memorizeTimer?.cancel();
    _sensorSubscription?.cancel();
    _sensorService.stopListening();

    final snap = _engine.snapshot;
    emit(GamePausedState(round: snap.round, score: snap.score));
  }

  void resumeGame() {
    if (!_isPaused) return;
    _isPaused = false;
    final snap = _engine.snapshot;
    if (_isMemorizing) {
      _startMemorizePhase(snap);
    } else {
      _activatePlayableRound(snap);
    }
  }

  Future<bool> activatePowerUp(PowerUpType type) async {
    if (_isPaused || _isResolvingRound || _isMemorizing) return false;
    if (_powerUpUsedThisRound && type != PowerUpType.shield) {
      emit(
        GamePowerUpNotice(
          message: 'Only 1 power-up per round!',
          isError: true,
        ),
      );
      _emitRoundActive();
      return false;
    }
    if (type == PowerUpType.shield && _hasShield) {
      emit(GamePowerUpNotice(message: 'Shield already active!', isError: true));
      _emitRoundActive();
      return false;
    }
    if (type == PowerUpType.freezeTime && _isTimeFrozen) {
      emit(
        GamePowerUpNotice(message: 'Time is already frozen!', isError: true),
      );
      _emitRoundActive();
      return false;
    }

    final hadInInventory = await _prefs.consumePowerUp(type.id);
    if (!hadInInventory) {
      if (_prefs.coins < type.cost) {
        _soundService.playSound(GameSoundType.error);
        emit(
          GamePowerUpNotice(
            message: 'Not enough coins (${type.cost} needed)!',
            isError: true,
          ),
        );
        _emitRoundActive();
        return false;
      }
      await _prefs.spendCoins(type.cost);
    }

    _powerUpUsedThisSession = true;
    if (type != PowerUpType.shield) {
      _powerUpUsedThisRound = true;
    }
    _soundService
      ..playSound(GameSoundType.coin)
      ..vibrateSuccess();

    switch (type) {
      case PowerUpType.extraTime:
        _totalMs += EconomyConfig.extraTimeMs;
        _remainingMs += EconomyConfig.extraTimeMs;
        remainingMsNotifier.value = _remainingMs;
      case PowerUpType.freezeTime:
        _isTimeFrozen = true;
        _freezeTimer?.cancel();
        _freezeTimer = Timer(
          const Duration(milliseconds: EconomyConfig.freezeTimeMs),
          () {
            _isTimeFrozen = false;
            if (!isClosed && !_isResolvingRound && !_isPaused) {
              _emitRoundActive();
            }
          },
        );
      case PowerUpType.shield:
        _hasShield = true;
      case PowerUpType.skipChallenge:
        _engine.skipCurrentChallenge();
        _beginCurrentChallenge();
        return true;
      case PowerUpType.hint:
        final ch = _engine.snapshot.currentChallenge;
        if (ch.succeedsOnTimeout) {
          _activeHint = 'Hint: Do NOT touch anything!';
        } else if (ch.targetColors.isNotEmpty) {
          _activeHint =
              'Hint: Target is ${ch.targetColors.map((c) => c.label).join(', ')}';
        } else {
          _activeHint = 'Hint: Follow the motion prompt!';
        }
    }

    _emitRoundActive();
    return true;
  }

  void _cancelAllTimersAndSensors() {
    _roundTimer?.cancel();
    _transitionTimer?.cancel();
    _memorizeTimer?.cancel();
    _freezeTimer?.cancel();
    _sensorSubscription?.cancel();
    _sensorSubscription = null;
    _sensorService.stopListening();
  }

  @override
  Future<void> close() async {
    _cancelAllTimersAndSensors();
    remainingMsNotifier.dispose();
    return super.close();
  }
}
