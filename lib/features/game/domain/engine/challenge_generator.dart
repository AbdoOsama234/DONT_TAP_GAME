import 'dart:math';

import '../entities/challenge.dart';
import '../entities/game_enums.dart';

class ChallengeGenerator {
  final Random _random;
  int _counter = 0;

  ChallengeGenerator({Random? random}) : _random = random ?? Random();

  static const List<GameButtonColor> _allColors = GameButtonColor.values;

  GameButtonColor _pickColor([GameButtonColor? exclude]) {
    final pool = exclude == null
        ? _allColors
        : _allColors.where((c) => c != exclude).toList();
    return pool[_random.nextInt(pool.length)];
  }

  Set<GameButtonColor> _otherColors(GameButtonColor excluded) {
    return _allColors.where((c) => c != excluded).toSet();
  }

  /// Base time limit scales down smoothly as difficulty increases (1..10).
  int _baseTimeMs(int difficulty) {
    final clamped = difficulty.clamp(1, 10);
    return (3900 - (clamped - 1) * 210).clamp(1800, 3900);
  }

  int _rewardFor(int difficulty, {int bonus = 0}) {
    return 10 + (difficulty.clamp(1, 10) * 2) + bonus;
  }

  List<ChallengeType> allowedTypesForEndless(int round) {
    if (round <= 2) {
      return const [ChallengeType.tapSpecific, ChallengeType.avoidSpecific];
    }
    if (round <= 5) {
      return const [
        ChallengeType.tapSpecific,
        ChallengeType.avoidSpecific,
        ChallengeType.dontTouch,
        ChallengeType.tapAllExcept,
      ];
    }
    if (round <= 9) {
      return const [
        ChallengeType.tapSpecific,
        ChallengeType.avoidSpecific,
        ChallengeType.dontTouch,
        ChallengeType.tapAllExcept,
        ChallengeType.tapOpposite,
        ChallengeType.tapFast,
      ];
    }
    return ChallengeType.values;
  }

  Challenge generate({
    required int round,
    required int difficulty,
    List<ChallengeType>? allowedTypes,
    ChallengeType? forceType,
  }) {
    final types = (allowedTypes != null && allowedTypes.isNotEmpty)
        ? allowedTypes
        : allowedTypesForEndless(round);
    final chosenType = forceType ?? types[_random.nextInt(types.length)];
    final clampedDiff = difficulty.clamp(1, 10);
    final id = 'ch_${round}_${++_counter}';

    switch (chosenType) {
      case ChallengeType.tapSpecific:
        final target = _pickColor();
        final deceptive = clampedDiff >= 2 ? _pickColor(target) : target;
        return Challenge(
          id: id,
          type: ChallengeType.tapSpecific,
          instruction: 'TAP THE ${target.label} BUTTON!',
          subtitle: clampedDiff >= 2 ? 'Read the word, not the ink!' : null,
          badgeText: clampedDiff >= 2 ? 'TRICKY INK' : 'TAP',
          displayColor: deceptive,
          targetColors: {target},
          timeLimitMs: _baseTimeMs(clampedDiff),
          difficulty: clampedDiff,
          scoreReward: _rewardFor(clampedDiff),
        );

      case ChallengeType.avoidSpecific:
        final forbidden = _pickColor();
        final deceptive = clampedDiff >= 2 ? _pickColor(forbidden) : forbidden;
        return Challenge(
          id: id,
          type: ChallengeType.avoidSpecific,
          instruction: "DON'T TAP ${forbidden.label}!",
          subtitle: 'Tap any other color',
          badgeText: "DON'T TAP",
          displayColor: deceptive,
          targetColors: _otherColors(forbidden),
          forbiddenColors: {forbidden},
          timeLimitMs: _baseTimeMs(clampedDiff) + 200,
          difficulty: clampedDiff,
          scoreReward: _rewardFor(clampedDiff, bonus: 3),
        );

      case ChallengeType.tapAllExcept:
        final excluded = _pickColor();
        return Challenge(
          id: id,
          type: ChallengeType.tapAllExcept,
          instruction: 'TAP ALL EXCEPT ${excluded.label}!',
          subtitle: 'Tap the 3 safe buttons',
          badgeText: 'MULTI TAP',
          displayColor: _pickColor(excluded),
          targetColors: _otherColors(excluded),
          forbiddenColors: {excluded},
          requiredCount: 3,
          timeLimitMs: _baseTimeMs(clampedDiff) + 1200,
          difficulty: clampedDiff,
          scoreReward: _rewardFor(clampedDiff, bonus: 8),
        );

      case ChallengeType.dontTouch:
        final holdMs = (3200 - clampedDiff * 80).clamp(2200, 3200);
        return Challenge(
          id: id,
          type: ChallengeType.dontTouch,
          instruction: "DON'T TOUCH ANYTHING!",
          subtitle: 'Hands off until time runs out',
          badgeText: 'FREEZE',
          displayColor: GameButtonColor.red,
          timeLimitMs: holdMs,
          difficulty: clampedDiff,
          scoreReward: _rewardFor(clampedDiff, bonus: 5),
          succeedsOnTimeout: true,
        );

      case ChallengeType.tapOpposite:
        final baseColor = _pickColor();
        final opposite = baseColor.opposite;
        return Challenge(
          id: id,
          type: ChallengeType.tapOpposite,
          instruction: 'TAP OPPOSITE OF ${baseColor.label}!',
          subtitle: 'Blue ↔ Yellow  •  Green ↔ Red',
          badgeText: 'OPPOSITE',
          displayColor: baseColor,
          targetColors: {opposite},
          timeLimitMs: _baseTimeMs(clampedDiff) + 600,
          difficulty: clampedDiff,
          scoreReward: _rewardFor(clampedDiff, bonus: 6),
        );

      case ChallengeType.tapFast:
        final target = _pickColor();
        final requiredTaps = (4 + (clampedDiff ~/ 2)).clamp(4, 8);
        return Challenge(
          id: id,
          type: ChallengeType.tapFast,
          instruction: 'TAP ${target.label} $requiredTaps TIMES!',
          subtitle: 'Tap as fast as possible!',
          badgeText: 'SPEED RUSH',
          displayColor: target,
          targetColors: {target},
          requiredCount: requiredTaps,
          timeLimitMs: 3200 + (requiredTaps * 220),
          difficulty: clampedDiff,
          scoreReward: _rewardFor(clampedDiff, bonus: 10),
        );

      case ChallengeType.memorizeSequence:
        final length = clampedDiff <= 2
            ? 2
            : clampedDiff <= 5
            ? 3
            : clampedDiff <= 8
            ? 4
            : 5;
        final sequence = List<GameButtonColor>.generate(
          length,
          (_) => _pickColor(),
        );
        final memorizeMs = length * 620 + 300;
        return Challenge(
          id: id,
          type: ChallengeType.memorizeSequence,
          instruction: 'REPEAT THE SEQUENCE!',
          subtitle: 'Watch closely, then tap $length colors in order',
          badgeText: 'MEMORY',
          sequence: sequence,
          requiredCount: length,
          memorizePhaseMs: memorizeMs,
          timeLimitMs: _baseTimeMs(clampedDiff) + (length * 750),
          difficulty: clampedDiff,
          scoreReward: _rewardFor(clampedDiff, bonus: 12),
        );

      case ChallengeType.shakePhone:
        return Challenge(
          id: id,
          type: ChallengeType.shakePhone,
          instruction: 'SHAKE YOUR PHONE!',
          subtitle: 'Give it a quick shake before time runs out',
          badgeText: 'MOTION',
          displayColor: GameButtonColor.yellow,
          timeLimitMs: _baseTimeMs(clampedDiff) + 1200,
          difficulty: clampedDiff,
          scoreReward: _rewardFor(clampedDiff, bonus: 8),
        );

      case ChallengeType.tiltPhone:
        final direction = _random.nextBool()
            ? TiltDirection.left
            : TiltDirection.right;
        final dirLabel = direction == TiltDirection.left ? 'LEFT' : 'RIGHT';
        return Challenge(
          id: id,
          type: ChallengeType.tiltPhone,
          instruction: 'TILT PHONE $dirLabel!',
          subtitle: 'Tilt your device to the ${dirLabel.toLowerCase()}',
          badgeText: 'TILT',
          displayColor: GameButtonColor.blue,
          tiltDirection: direction,
          timeLimitMs: _baseTimeMs(clampedDiff) + 1200,
          difficulty: clampedDiff,
          scoreReward: _rewardFor(clampedDiff, bonus: 8),
        );

      case ChallengeType.reversedInstruction:
        final color = _pickColor();
        final invertTap = _random.nextBool();
        if (invertTap) {
          // Displays "TAP <COLOR>" with REVERSED badge => do NOT tap that color.
          return Challenge(
            id: id,
            type: ChallengeType.reversedInstruction,
            instruction: 'TAP ${color.label}!',
            subtitle: 'REVERSED! Do the opposite — tap another color',
            badgeText: 'REVERSED',
            displayColor: _pickColor(color),
            targetColors: _otherColors(color),
            forbiddenColors: {color},
            timeLimitMs: _baseTimeMs(clampedDiff) + 700,
            difficulty: clampedDiff,
            scoreReward: _rewardFor(clampedDiff, bonus: 10),
          );
        } else {
          // Displays "DON'T TAP <COLOR>" with REVERSED badge => MUST tap that color.
          return Challenge(
            id: id,
            type: ChallengeType.reversedInstruction,
            instruction: "DON'T TAP ${color.label}!",
            subtitle: 'REVERSED! Do the opposite — tap ${color.label}',
            badgeText: 'REVERSED',
            displayColor: _pickColor(color),
            targetColors: {color},
            forbiddenColors: _otherColors(color),
            timeLimitMs: _baseTimeMs(clampedDiff) + 700,
            difficulty: clampedDiff,
            scoreReward: _rewardFor(clampedDiff, bonus: 10),
          );
        }
    }
  }
}
