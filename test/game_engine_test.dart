import 'dart:math';

import 'package:dont_tap/core/services/sensor_service.dart';
import 'package:dont_tap/features/game/domain/engine/challenge_generator.dart';
import 'package:dont_tap/features/game/domain/engine/challenge_validator.dart';
import 'package:dont_tap/features/game/domain/engine/game_engine.dart';
import 'package:dont_tap/features/game/domain/entities/challenge.dart';
import 'package:dont_tap/features/game/domain/entities/game_enums.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const validator = ChallengeValidator();

  group('ChallengeValidator - all 10 challenge types', () {
    test('1. tapSpecific succeeds on target and fails on wrong or timeout', () {
      const challenge = Challenge(
        id: 't1',
        type: ChallengeType.tapSpecific,
        instruction: 'TAP THE RED BUTTON!',
        targetColors: {GameButtonColor.red},
        timeLimitMs: 3000,
        difficulty: 1,
        scoreReward: 12,
      );

      final win = validator.validateButtonTap(
        challenge: challenge,
        tappedColor: GameButtonColor.red,
        progress: const ChallengeProgress(),
      );
      expect(win.outcome, RoundOutcome.success);

      final fail = validator.validateButtonTap(
        challenge: challenge,
        tappedColor: GameButtonColor.blue,
        progress: const ChallengeProgress(),
      );
      expect(fail.outcome, RoundOutcome.failure);

      final timeout = validator.validateTimeout(
        challenge: challenge,
        progress: const ChallengeProgress(),
      );
      expect(timeout.outcome, RoundOutcome.failure);
    });

    test('2. avoidSpecific succeeds on safe color and fails on forbidden', () {
      const challenge = Challenge(
        id: 't2',
        type: ChallengeType.avoidSpecific,
        instruction: "DON'T TAP GREEN!",
        targetColors: {
          GameButtonColor.blue,
          GameButtonColor.yellow,
          GameButtonColor.red,
        },
        forbiddenColors: {GameButtonColor.green},
        timeLimitMs: 3000,
        difficulty: 1,
        scoreReward: 15,
      );

      final win = validator.validateButtonTap(
        challenge: challenge,
        tappedColor: GameButtonColor.yellow,
        progress: const ChallengeProgress(),
      );
      expect(win.outcome, RoundOutcome.success);

      final fail = validator.validateButtonTap(
        challenge: challenge,
        tappedColor: GameButtonColor.green,
        progress: const ChallengeProgress(),
      );
      expect(fail.outcome, RoundOutcome.failure);
    });

    test('3. tapAllExcept requires all 3 non-excluded colors', () {
      const challenge = Challenge(
        id: 't3',
        type: ChallengeType.tapAllExcept,
        instruction: 'TAP ALL EXCEPT YELLOW!',
        targetColors: {
          GameButtonColor.blue,
          GameButtonColor.green,
          GameButtonColor.red,
        },
        forbiddenColors: {GameButtonColor.yellow},
        requiredCount: 3,
        timeLimitMs: 4000,
        difficulty: 2,
        scoreReward: 20,
      );

      var progress = const ChallengeProgress();

      var res = validator.validateButtonTap(
        challenge: challenge,
        tappedColor: GameButtonColor.blue,
        progress: progress,
      );
      expect(res.outcome, RoundOutcome.inProgress);
      progress = res.progress;

      // Re-tapping blue does not complete or fail.
      res = validator.validateButtonTap(
        challenge: challenge,
        tappedColor: GameButtonColor.blue,
        progress: progress,
      );
      expect(res.outcome, RoundOutcome.inProgress);
      expect(res.progress.count, 1);

      res = validator.validateButtonTap(
        challenge: challenge,
        tappedColor: GameButtonColor.green,
        progress: res.progress,
      );
      expect(res.outcome, RoundOutcome.inProgress);

      res = validator.validateButtonTap(
        challenge: challenge,
        tappedColor: GameButtonColor.red,
        progress: res.progress,
      );
      expect(res.outcome, RoundOutcome.success);

      final trap = validator.validateButtonTap(
        challenge: challenge,
        tappedColor: GameButtonColor.yellow,
        progress: const ChallengeProgress(),
      );
      expect(trap.outcome, RoundOutcome.failure);
    });

    test('4. dontTouch fails on tap/screen touch and succeeds on timeout', () {
      const challenge = Challenge(
        id: 't4',
        type: ChallengeType.dontTouch,
        instruction: "DON'T TOUCH ANYTHING!",
        timeLimitMs: 2800,
        difficulty: 2,
        scoreReward: 19,
        succeedsOnTimeout: true,
      );

      final btnFail = validator.validateButtonTap(
        challenge: challenge,
        tappedColor: GameButtonColor.blue,
        progress: const ChallengeProgress(),
      );
      expect(btnFail.outcome, RoundOutcome.failure);

      final screenFail = validator.validateScreenTouch(
        challenge: challenge,
        progress: const ChallengeProgress(),
      );
      expect(screenFail.outcome, RoundOutcome.failure);

      final timeoutWin = validator.validateTimeout(
        challenge: challenge,
        progress: const ChallengeProgress(),
      );
      expect(timeoutWin.outcome, RoundOutcome.success);
    });

    test('5. tapOpposite pairs blue<->yellow and green<->red', () {
      expect(GameButtonColor.blue.opposite, GameButtonColor.yellow);
      expect(GameButtonColor.yellow.opposite, GameButtonColor.blue);
      expect(GameButtonColor.green.opposite, GameButtonColor.red);
      expect(GameButtonColor.red.opposite, GameButtonColor.green);

      const challenge = Challenge(
        id: 't5',
        type: ChallengeType.tapOpposite,
        instruction: 'TAP OPPOSITE OF BLUE!',
        targetColors: {GameButtonColor.yellow},
        timeLimitMs: 3200,
        difficulty: 3,
        scoreReward: 22,
      );

      expect(
        validator
            .validateButtonTap(
              challenge: challenge,
              tappedColor: GameButtonColor.yellow,
              progress: const ChallengeProgress(),
            )
            .outcome,
        RoundOutcome.success,
      );
      expect(
        validator
            .validateButtonTap(
              challenge: challenge,
              tappedColor: GameButtonColor.blue,
              progress: const ChallengeProgress(),
            )
            .outcome,
        RoundOutcome.failure,
      );
    });

    test('6. tapFast counts rapid taps until requiredCount', () {
      const challenge = Challenge(
        id: 't6',
        type: ChallengeType.tapFast,
        instruction: 'TAP RED 4 TIMES!',
        targetColors: {GameButtonColor.red},
        requiredCount: 4,
        timeLimitMs: 3500,
        difficulty: 2,
        scoreReward: 24,
      );

      var progress = const ChallengeProgress();
      for (int i = 0; i < 3; i++) {
        final res = validator.validateButtonTap(
          challenge: challenge,
          tappedColor: GameButtonColor.red,
          progress: progress,
        );
        expect(res.outcome, RoundOutcome.inProgress);
        progress = res.progress;
      }

      final finalRes = validator.validateButtonTap(
        challenge: challenge,
        tappedColor: GameButtonColor.red,
        progress: progress,
      );
      expect(finalRes.outcome, RoundOutcome.success);

      final wrongTap = validator.validateButtonTap(
        challenge: challenge,
        tappedColor: GameButtonColor.green,
        progress: progress,
      );
      expect(wrongTap.outcome, RoundOutcome.failure);
    });

    test('7. memorizeSequence validates exact color order', () {
      const challenge = Challenge(
        id: 't7',
        type: ChallengeType.memorizeSequence,
        instruction: 'REPEAT THE SEQUENCE!',
        sequence: [
          GameButtonColor.red,
          GameButtonColor.blue,
          GameButtonColor.green,
        ],
        requiredCount: 3,
        memorizePhaseMs: 2100,
        timeLimitMs: 5000,
        difficulty: 4,
        scoreReward: 30,
      );

      var progress = const ChallengeProgress();
      var res = validator.validateButtonTap(
        challenge: challenge,
        tappedColor: GameButtonColor.red,
        progress: progress,
      );
      expect(res.outcome, RoundOutcome.inProgress);
      progress = res.progress;

      // Wrong 2nd color fails immediately
      final wrong = validator.validateButtonTap(
        challenge: challenge,
        tappedColor: GameButtonColor.yellow,
        progress: progress,
      );
      expect(wrong.outcome, RoundOutcome.failure);

      res = validator.validateButtonTap(
        challenge: challenge,
        tappedColor: GameButtonColor.blue,
        progress: progress,
      );
      expect(res.outcome, RoundOutcome.inProgress);

      res = validator.validateButtonTap(
        challenge: challenge,
        tappedColor: GameButtonColor.green,
        progress: res.progress,
      );
      expect(res.outcome, RoundOutcome.success);
    });

    test('8. shakePhone succeeds on shake sensor action', () {
      const challenge = Challenge(
        id: 't8',
        type: ChallengeType.shakePhone,
        instruction: 'SHAKE YOUR PHONE!',
        timeLimitMs: 4000,
        difficulty: 3,
        scoreReward: 24,
      );

      final btnIgnored = validator.validateButtonTap(
        challenge: challenge,
        tappedColor: GameButtonColor.blue,
        progress: const ChallengeProgress(),
      );
      expect(btnIgnored.outcome, RoundOutcome.inProgress);

      final shaken = validator.validateSensorAction(
        challenge: challenge,
        action: GameSensorAction.shake,
        progress: const ChallengeProgress(),
      );
      expect(shaken.outcome, RoundOutcome.success);
    });

    test('9. tiltPhone succeeds only on matching tilt direction', () {
      const challenge = Challenge(
        id: 't9',
        type: ChallengeType.tiltPhone,
        instruction: 'TILT PHONE LEFT!',
        tiltDirection: TiltDirection.left,
        timeLimitMs: 4000,
        difficulty: 4,
        scoreReward: 26,
      );

      final wrongTilt = validator.validateSensorAction(
        challenge: challenge,
        action: GameSensorAction.tiltRight,
        progress: const ChallengeProgress(),
      );
      expect(wrongTilt.outcome, RoundOutcome.inProgress);

      final rightTilt = validator.validateSensorAction(
        challenge: challenge,
        action: GameSensorAction.tiltLeft,
        progress: const ChallengeProgress(),
      );
      expect(rightTilt.outcome, RoundOutcome.success);
    });

    test('10. reversedInstruction inverts target/forbidden logic', () {
      const challenge = Challenge(
        id: 't10',
        type: ChallengeType.reversedInstruction,
        instruction: 'TAP BLUE!',
        subtitle: 'REVERSED! Do the opposite — tap another color',
        targetColors: {
          GameButtonColor.green,
          GameButtonColor.yellow,
          GameButtonColor.red,
        },
        forbiddenColors: {GameButtonColor.blue},
        timeLimitMs: 3600,
        difficulty: 5,
        scoreReward: 30,
      );

      expect(
        validator
            .validateButtonTap(
              challenge: challenge,
              tappedColor: GameButtonColor.blue,
              progress: const ChallengeProgress(),
            )
            .outcome,
        RoundOutcome.failure,
      );
      expect(
        validator
            .validateButtonTap(
              challenge: challenge,
              tappedColor: GameButtonColor.red,
              progress: const ChallengeProgress(),
            )
            .outcome,
        RoundOutcome.success,
      );
    });
  });

  group('ChallengeGenerator & GameEngine', () {
    test('ChallengeGenerator produces every ChallengeType cleanly', () {
      final generator = ChallengeGenerator(random: Random(42));
      for (final type in ChallengeType.values) {
        final challenge = generator.generate(
          round: 5,
          difficulty: 5,
          forceType: type,
        );
        expect(challenge.type, type);
        expect(challenge.timeLimitMs, greaterThan(1500));
        expect(challenge.instruction, isNotEmpty);
      }
    });

    test(
      'GameEngine endless mode increases score, streak, and handles extra chance',
      () {
        final engine = GameEngine();
        final start = engine.startSession(
          mode: GameMode.endless,
          customRandom: Random(10),
        );
        expect(start.round, 1);
        expect(start.score, 0);

        // Force a winning move for round 1
        final c1 = engine.snapshot.currentChallenge;
        final winColor = c1.targetColors.first;
        final res1 = engine.handleButtonTap(winColor, remainingMs: 2500);
        expect(res1.outcome, RoundOutcome.success);
        expect(engine.snapshot.score, greaterThan(0));
        expect(engine.snapshot.streak, 1);

        engine.advanceToNextRound();
        expect(engine.snapshot.round, 2);

        // Force timeout failure on round 2 (ensure non-dontTouch or handle accordingly)
        if (engine.snapshot.currentChallenge.succeedsOnTimeout) {
          engine.handleScreenTouch(remainingMs: 1000);
        } else {
          engine.handleTimeout();
        }
        expect(engine.snapshot.isGameOver, isTrue);

        final resumed = engine.continueWithExtraChance();
        expect(resumed.isGameOver, isFalse);
        expect(resumed.usedExtraChance, isTrue);
      },
    );

    test('GameEngine completes Level 1 after clearing required rounds', () {
      final engine = GameEngine()
        ..startSession(
          mode: GameMode.level,
          levelNumber: 1,
          customRandom: Random(7),
        );
      final targetRounds = engine.snapshot.levelConfig!.requiredRounds;

      for (int i = 1; i <= targetRounds; i++) {
        final c = engine.snapshot.currentChallenge;
        final winColor = c.targetColors.first;
        final res = engine.handleButtonTap(winColor, remainingMs: 3000);
        expect(res.outcome, RoundOutcome.success);
        if (i < targetRounds) {
          expect(engine.snapshot.isLevelCompleted, isFalse);
          engine.advanceToNextRound();
        }
      }

      expect(engine.snapshot.isLevelCompleted, isTrue);
      expect(engine.snapshot.starsEarned, 3);
      expect(
        engine.snapshot.coinsEarned,
        greaterThanOrEqualTo(engine.snapshot.levelConfig!.coinReward),
      );
    });
  });
}
