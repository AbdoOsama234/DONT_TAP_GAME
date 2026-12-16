abstract class DailyChallengeState {}

class DailyChallengeInitial extends DailyChallengeState {}

class DailyChallengeLoaded extends DailyChallengeState {}

class DailyRewardClaimed extends DailyChallengeState {
  final int rewardCoins;
  DailyRewardClaimed({required this.rewardCoins});
}
