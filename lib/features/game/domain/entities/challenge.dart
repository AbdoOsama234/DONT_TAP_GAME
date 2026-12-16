import 'package:equatable/equatable.dart';
import 'game_enums.dart';

class Challenge extends Equatable {
  final String id;
  final ChallengeType type;
  final String instruction;
  final String? subtitle;
  final String? badgeText;
  final GameButtonColor? displayColor;
  final Set<GameButtonColor> targetColors;
  final Set<GameButtonColor> forbiddenColors;
  final List<GameButtonColor> sequence;
  final int requiredCount;
  final TiltDirection? tiltDirection;
  final int timeLimitMs;
  final int memorizePhaseMs;
  final int difficulty;
  final int scoreReward;
  final bool succeedsOnTimeout;

  const Challenge({
    required this.id,
    required this.type,
    required this.instruction,
    this.subtitle,
    this.badgeText,
    this.displayColor,
    this.targetColors = const {},
    this.forbiddenColors = const {},
    this.sequence = const [],
    this.requiredCount = 1,
    this.tiltDirection,
    required this.timeLimitMs,
    this.memorizePhaseMs = 0,
    required this.difficulty,
    required this.scoreReward,
    this.succeedsOnTimeout = false,
  });

  bool get isSensorChallenge =>
      type == ChallengeType.shakePhone || type == ChallengeType.tiltPhone;

  bool get hasMemorizePhase =>
      type == ChallengeType.memorizeSequence && memorizePhaseMs > 0;

  @override
  List<Object?> get props => [
    id,
    type,
    instruction,
    subtitle,
    badgeText,
    displayColor,
    targetColors,
    forbiddenColors,
    sequence,
    requiredCount,
    tiltDirection,
    timeLimitMs,
    memorizePhaseMs,
    difficulty,
    scoreReward,
    succeedsOnTimeout,
  ];
}
