enum PowerUpType {
  extraTime,
  freezeTime,
  shield,
  skipChallenge,
  hint;

  String get id => name;

  String get title {
    switch (this) {
      case PowerUpType.extraTime:
        return 'Extra Time';
      case PowerUpType.freezeTime:
        return 'Freeze Time';
      case PowerUpType.shield:
        return 'Shield';
      case PowerUpType.skipChallenge:
        return 'Skip Challenge';
      case PowerUpType.hint:
        return 'Hint';
    }
  }

  String get description {
    switch (this) {
      case PowerUpType.extraTime:
        return 'Adds 2 seconds to the current round.';
      case PowerUpType.freezeTime:
        return 'Freezes the countdown for 2 seconds.';
      case PowerUpType.shield:
        return 'Protects you from one incorrect action.';
      case PowerUpType.skipChallenge:
        return 'Replaces the current challenge with a new one.';
      case PowerUpType.hint:
        return 'Shows a helpful hint without auto-completing.';
    }
  }

  int get cost {
    switch (this) {
      case PowerUpType.extraTime:
        return EconomyConfig.extraTimeCost;
      case PowerUpType.freezeTime:
        return EconomyConfig.freezeTimeCost;
      case PowerUpType.shield:
        return EconomyConfig.shieldCost;
      case PowerUpType.skipChallenge:
        return EconomyConfig.skipChallengeCost;
      case PowerUpType.hint:
        return EconomyConfig.hintCost;
    }
  }
}

class EconomyConfig {
  EconomyConfig._();

  // Coin rewards
  static const int roundSuccessCoins = 5;
  static const int levelCompletionCoins = 50;
  static const int perfectLevelBonusCoins = 50;
  static const int streakMilestoneInterval = 5;
  static const int streakMilestoneBonus = 15;
  static const int dailyBaseReward = 60;
  static const int dailyStreakStep = 10;

  // Power-up prices
  static const int extraTimeCost = 100;
  static const int freezeTimeCost = 150;
  static const int shieldCost = 250;
  static const int skipChallengeCost = 75;
  static const int hintCost = 50;

  // Power-up effects
  static const int extraTimeMs = 2000;
  static const int freezeTimeMs = 2000;
}
