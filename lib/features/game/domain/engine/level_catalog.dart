import '../entities/economy_config.dart';
import '../entities/game_enums.dart';
import '../entities/level_config.dart';

class LevelCatalog {
  static final List<LevelConfig> levels = _buildLevels();

  static List<LevelConfig> _buildLevels() {
    final List<LevelConfig> result = [];

    for (int i = 1; i <= 50; i++) {
      final zone = _zoneFor(i);
      final difficulty = ((i - 1) ~/ 5) + 1; // 1..10
      final requiredRounds = 5 + ((i - 1) ~/ 4); // 5..17 rounds
      final timeLimitMs = (3900 - ((i - 1) * 42)).clamp(1750, 3900);
      final targetScore = requiredRounds * (10 + difficulty * 2);
      final coinReward = EconomyConfig.levelCompletionCoins + (zone.index * 10);

      result.add(
        LevelConfig(
          levelNumber: i,
          name: _nameFor(i, zone),
          description: _descriptionFor(i, zone),
          zone: zone,
          requiredRounds: requiredRounds,
          targetScore: targetScore,
          difficulty: difficulty,
          timeLimitMs: timeLimitMs,
          coinReward: coinReward,
          availableColors: _colorsFor(i),
          allowedTypes: _allowedTypesFor(i, zone),
        ),
      );
    }

    return List.unmodifiable(result);
  }

  static LevelZone _zoneFor(int level) {
    if (level <= 10) return LevelZone.beginner;
    if (level <= 20) return LevelZone.speed;
    if (level <= 30) return LevelZone.brain;
    if (level <= 40) return LevelZone.chaos;
    return LevelZone.expert;
  }

  static List<GameButtonColor> _colorsFor(int level) {
    if (level <= 2) {
      return const [GameButtonColor.blue, GameButtonColor.red];
    }
    if (level <= 4) {
      return const [
        GameButtonColor.blue,
        GameButtonColor.green,
        GameButtonColor.red,
      ];
    }
    return GameButtonColor.values;
  }

  static List<ChallengeType> _allowedTypesFor(int level, LevelZone zone) {
    switch (zone) {
      case LevelZone.beginner:
        if (level <= 3) {
          return const [
            ChallengeType.tapSpecific,
            ChallengeType.avoidSpecific,
          ];
        }
        if (level <= 6) {
          return const [
            ChallengeType.tapSpecific,
            ChallengeType.avoidSpecific,
            ChallengeType.dontTouch,
          ];
        }
        return const [
          ChallengeType.tapSpecific,
          ChallengeType.avoidSpecific,
          ChallengeType.dontTouch,
          ChallengeType.tapAllExcept,
        ];

      case LevelZone.speed:
        return const [
          ChallengeType.tapFast,
          ChallengeType.speedRush,
          ChallengeType.survival,
          ChallengeType.tapSpecific,
          ChallengeType.avoidSpecific,
          ChallengeType.tapAllExcept,
        ];

      case LevelZone.brain:
        return const [
          ChallengeType.tapOpposite,
          ChallengeType.reversedInstruction,
          ChallengeType.memorizeSequence,
          ChallengeType.colorSwap,
          ChallengeType.distraction,
          ChallengeType.dontTouch,
        ];

      case LevelZone.chaos:
        return const [
          ChallengeType.doubleTrouble,
          ChallengeType.noMistake,
          ChallengeType.shakePhone,
          ChallengeType.tiltPhone,
          ChallengeType.colorSwap,
          ChallengeType.reversedInstruction,
          ChallengeType.distraction,
          ChallengeType.randomChaos,
        ];

      case LevelZone.expert:
        return ChallengeType.values;
    }
  }

  static String _nameFor(int level, LevelZone zone) {
    const customNames = <int, String>{
      1: 'First Reflex',
      2: 'Two-Color Warmup',
      3: 'Avoid the Trap',
      4: 'Hands Off',
      5: 'Triple Threat',
      11: 'Speed Demon',
      15: 'Survival Sprint',
      21: 'Opposite Day',
      25: 'Memory Flash',
      31: 'Double Trouble',
      35: 'Chaos Gauntlet',
      41: 'Expert Precision',
      50: "DON'T TAP Grandmaster",
    };
    return customNames[level] ?? '${zone.title} Stage $level';
  }

  static String _descriptionFor(int level, LevelZone zone) {
    switch (zone) {
      case LevelZone.beginner:
        return 'Learn the core rules and avoid simple traps.';
      case LevelZone.speed:
        return 'Faster timers, rapid taps, and survival pressure.';
      case LevelZone.brain:
        return 'Memory sequences, reversed rules, and color swaps.';
      case LevelZone.chaos:
        return 'Double targets, distractions, and motion challenges.';
      case LevelZone.expert:
        return 'Maximum speed with every deception combined.';
    }
  }

  static LevelConfig getLevel(int levelNumber) {
    return levels.firstWhere(
      (l) => l.levelNumber == levelNumber,
      orElse: () => levels.first,
    );
  }

  static LevelConfig dailyChallengeConfig(DateTime date) {
    return LevelConfig(
      levelNumber: 0,
      name: 'Daily Gauntlet',
      description: '8 deceptive challenges refreshed every day!',
      zone: LevelZone.chaos,
      requiredRounds: 8,
      targetScore: 150,
      difficulty: (date.day % 5) + 4,
      coinReward: EconomyConfig.dailyBaseReward,
      allowedTypes: ChallengeType.values,
    );
  }
}
