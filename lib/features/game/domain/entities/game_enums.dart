enum GameButtonColor {
  blue,
  green,
  yellow,
  red;

  String get label {
    switch (this) {
      case GameButtonColor.blue:
        return 'BLUE';
      case GameButtonColor.green:
        return 'GREEN';
      case GameButtonColor.yellow:
        return 'YELLOW';
      case GameButtonColor.red:
        return 'RED';
    }
  }

  /// Complementary opposite pairs:
  /// Blue <-> Yellow, Green <-> Red
  GameButtonColor get opposite {
    switch (this) {
      case GameButtonColor.blue:
        return GameButtonColor.yellow;
      case GameButtonColor.yellow:
        return GameButtonColor.blue;
      case GameButtonColor.green:
        return GameButtonColor.red;
      case GameButtonColor.red:
        return GameButtonColor.green;
    }
  }
}

enum GameMode { endless, level, daily }

enum ChallengeType {
  tapSpecific,
  avoidSpecific,
  tapAllExcept,
  dontTouch,
  tapOpposite,
  tapFast,
  memorizeSequence,
  shakePhone,
  tiltPhone,
  reversedInstruction,
  colorSwap,
  doubleTrouble,
  noMistake,
  speedRush,
  survival,
  distraction,
  randomChaos,
}

enum LevelZone {
  beginner,
  speed,
  brain,
  chaos,
  expert;

  String get title {
    switch (this) {
      case LevelZone.beginner:
        return 'Beginner';
      case LevelZone.speed:
        return 'Speed';
      case LevelZone.brain:
        return 'Brain';
      case LevelZone.chaos:
        return 'Chaos';
      case LevelZone.expert:
        return 'Expert';
    }
  }
}

enum TiltDirection { left, right }

enum RoundOutcome { inProgress, success, failure }
