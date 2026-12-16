import 'package:equatable/equatable.dart';
import 'game_enums.dart';

class LevelConfig extends Equatable {
  final int levelNumber;
  final String name;
  final String description;
  final int requiredRounds;
  final int targetScore;
  final int difficulty;
  final int coinReward;
  final List<ChallengeType> allowedTypes;

  const LevelConfig({
    required this.levelNumber,
    required this.name,
    required this.description,
    required this.requiredRounds,
    required this.targetScore,
    required this.difficulty,
    required this.coinReward,
    required this.allowedTypes,
  });

  @override
  List<Object?> get props => [
    levelNumber,
    name,
    description,
    requiredRounds,
    targetScore,
    difficulty,
    coinReward,
    allowedTypes,
  ];
}
