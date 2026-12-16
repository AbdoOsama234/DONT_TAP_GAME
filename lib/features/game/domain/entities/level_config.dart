import 'package:equatable/equatable.dart';
import 'game_enums.dart';

class LevelConfig extends Equatable {
  final int levelNumber;
  final String name;
  final String description;
  final LevelZone zone;
  final int requiredRounds;
  final int targetScore;
  final int difficulty;
  final int timeLimitMs;
  final int coinReward;
  final List<GameButtonColor> availableColors;
  final List<ChallengeType> allowedTypes;

  const LevelConfig({
    required this.levelNumber,
    required this.name,
    required this.description,
    this.zone = LevelZone.beginner,
    required this.requiredRounds,
    required this.targetScore,
    required this.difficulty,
    this.timeLimitMs = 3500,
    required this.coinReward,
    this.availableColors = GameButtonColor.values,
    required this.allowedTypes,
  });

  @override
  List<Object?> get props => [
        levelNumber,
        name,
        description,
        zone,
        requiredRounds,
        targetScore,
        difficulty,
        timeLimitMs,
        coinReward,
        availableColors,
        allowedTypes,
      ];
}
