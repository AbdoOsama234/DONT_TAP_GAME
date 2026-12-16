import 'package:dont_tap/core/app_colors.dart';
import 'package:dont_tap/core/app_router.dart';
import 'package:dont_tap/core/di/di.dart';
import 'package:dont_tap/core/services/sensor_service.dart';
import 'package:dont_tap/core/text_style.dart';
import 'package:dont_tap/features/game/controller/game_cubit.dart';
import 'package:dont_tap/features/game/controller/game_state.dart';
import 'package:dont_tap/features/game/domain/engine/challenge_validator.dart';
import 'package:dont_tap/features/game/domain/entities/challenge.dart';
import 'package:dont_tap/features/game/domain/entities/economy_config.dart';
import 'package:dont_tap/features/game/domain/entities/game_enums.dart';
import 'package:dont_tap/features/game/domain/entities/level_config.dart';
import 'package:dont_tap/features/game/view/screens/pause_screen.dart';
import 'package:dont_tap/features/game/view/widgets/game_color_button.dart';
import 'package:dont_tap/features/game/view/widgets/game_countdown_bar.dart';
import 'package:dont_tap/features/game/view/widgets/game_feedback_overlay.dart';
import 'package:dont_tap/features/game/view/widgets/game_instruction_card.dart';
import 'package:dont_tap/features/game/view/widgets/game_score_header.dart';
import 'package:dont_tap/features/results/view/screens/game_over_screen.dart';
import 'package:dont_tap/features/results/view/screens/level_result_screen.dart';
import 'package:dont_tap/features/shop/data/shop_catalog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class GameLaunchArgs {
  final GameMode mode;
  final int? levelNumber;

  const GameLaunchArgs({required this.mode, this.levelNumber});
}

class GameScreen extends StatelessWidget {
  final GameLaunchArgs args;

  const GameScreen({super.key, required this.args});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          getIt<GameCubit>()
            ..startGame(mode: args.mode, levelNumber: args.levelNumber),
      child: const _GameView(),
    );
  }
}

class _GameView extends StatelessWidget {
  const _GameView();

  Future<void> _openPauseDialog(BuildContext context) async {
    final cubit = GameCubit.get(context)..pauseGame();
    final snap = cubit.snapshot;
    final action = await PauseScreen.show(
      context,
      round: snap.round,
      score: snap.score,
    );
    if (!context.mounted) return;
    switch (action) {
      case PauseAction.restart:
        cubit.restartGame();
      case PauseAction.home:
        Navigator.pushNamedAndRemoveUntil(
          context,
          Routes.homeScreen,
          (route) => false,
        );
      case PauseAction.resume:
      case null:
        cubit.resumeGame();
    }
  }

  Future<void> _openGameOver(BuildContext context, GameOverState state) async {
    final cubit = GameCubit.get(context);
    final action = await Navigator.pushNamed(
      context,
      Routes.gameOverScreen,
      arguments: GameOverArgs(
        mode: state.mode,
        finalScore: state.finalScore,
        bestScore: state.bestScore,
        coinsEarned: state.coinsEarned,
        roundReached: state.roundReached,
        levelNumber: state.levelNumber,
        canUseExtraChance: state.canUseExtraChance,
        reason: state.reason,
      ),
    );
    if (!context.mounted) return;
    if (action == GameOverAction.retry) {
      cubit.restartGame();
    } else if (action == GameOverAction.extraChance) {
      await cubit.useExtraChance();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = GameCubit.get(context);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _openPauseDialog(context);
        }
      },
      child: BlocListener<GameCubit, GameState>(
        listener: (context, state) {
          if (state is GamePowerUpNotice) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                duration: const Duration(milliseconds: 1400),
                backgroundColor:
                    state.isError ? AppColors.gameRed : AppColors.gameGreen,
              ),
            );
          } else if (state is GameOverState) {
            _openGameOver(context, state);
          } else if (state is GameLevelCompletedState) {
            Navigator.pushReplacementNamed(
              context,
              Routes.levelResultScreen,
              arguments: LevelResultArgs(
                mode: state.mode,
                levelConfig: state.levelConfig,
                finalScore: state.finalScore,
                starsEarned: state.starsEarned,
                coinsEarned: state.coinsEarned,
                hasNextLevel: state.hasNextLevel,
              ),
            );
          }
        },
        child: Scaffold(
          body: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: cubit.onBackgroundScreenTap,
            child: Container(
              width: double.infinity,
              height: double.infinity,
              decoration: BoxDecoration(
                gradient: ShopCatalog.gradientForTheme(cubit.selectedTheme),
              ),
              child: SafeArea(
                child: BlocBuilder<GameCubit, GameState>(
                  builder: (context, state) {
                    final snap = cubit.snapshot;
                    Challenge challenge = snap.currentChallenge;
                    ChallengeProgress progress = snap.progress;
                    GameMode mode = snap.mode;
                    LevelConfig? levelConfig = snap.levelConfig;
                    int round = snap.round;
                    int score = snap.score;
                    int streak = snap.streak;
                    bool isMemorizing = false;
                    GameButtonColor? highlightedColor;
                    bool sensorUnavailable = false;
                    GameRoundFeedback? feedback;

                    if (state is GameMemorizingPhase) {
                      isMemorizing = true;
                      challenge = state.challenge;
                      highlightedColor = state.highlightedColor;
                    } else if (state is GameRoundActive) {
                      mode = state.mode;
                      levelConfig = state.levelConfig;
                      challenge = state.challenge;
                      progress = state.progress;
                      round = state.round;
                      score = state.score;
                      streak = state.streak;
                      sensorUnavailable = state.sensorUnavailable;
                    } else if (state is GameRoundFeedback) {
                      feedback = state;
                      challenge = state.challenge;
                      round = state.round;
                      score = state.score;
                      streak = state.streak;
                    }

                    return Stack(
                      alignment: Alignment.center,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 12,
                          ),
                          child: Column(
                            children: [
                              GameScoreHeader(
                                mode: mode,
                                levelConfig: levelConfig,
                                round: round,
                                score: score,
                                streak: streak,
                                onPause: () => _openPauseDialog(context),
                              ),
                              const SizedBox(height: 14),
                              GameCountdownBar(
                                remainingMsListenable:
                                    cubit.remainingMsNotifier,
                                totalMs: cubit.totalMs,
                                isMemorizing: isMemorizing,
                              ),
                              const SizedBox(height: 16),
                              GameInstructionCard(
                                challenge: challenge,
                                progress: progress,
                                isMemorizing: isMemorizing,
                              ),
                              if (challenge.isSensorChallenge) ...[
                                const SizedBox(height: 10),
                                _SensorBanner(
                                  challenge: challenge,
                                  sensorUnavailable: sensorUnavailable,
                                  onFallbackAction:
                                      cubit.triggerFallbackSensorAction,
                                ),
                              ],
                              if (cubit.activeHint != null) ...[
                                const SizedBox(height: 8),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.neonGold.withValues(
                                      alpha: 0.16,
                                    ),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: AppColors.neonGold,
                                    ),
                                  ),
                                  child: Text(
                                    cubit.activeHint!,
                                    textAlign: TextAlign.center,
                                    style: AppTextStyle.smallBody.copyWith(
                                      color: AppColors.neonGold,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                              const SizedBox(height: 12),
                              _PowerUpBar(
                                cubit: cubit,
                                enabled:
                                    !isMemorizing &&
                                    feedback == null &&
                                    !cubit.isPaused,
                              ),
                              const SizedBox(height: 12),
                              Expanded(
                                child: Builder(
                                  builder: (context) {
                                    Widget buildBtn(GameButtonColor color) {
                                      final isSeqHighlight =
                                          highlightedColor == color;
                                      final isMultiCompleted =
                                          challenge.type ==
                                              ChallengeType.tapAllExcept &&
                                          progress.tappedColors.contains(color);
                                      return GameColorButton(
                                        buttonColor: color,
                                        skinId: cubit.selectedSkin,
                                        isHighlighted: isSeqHighlight,
                                        isCompleted: isMultiCompleted,
                                        isDimmed: isMultiCompleted,
                                        enabled:
                                            !isMemorizing &&
                                            feedback == null &&
                                            !cubit.isPaused,
                                        onTap: () =>
                                            cubit.onColorButtonTap(color),
                                      );
                                    }

                                    return Column(
                                      children: [
                                        Expanded(
                                          child: Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.stretch,
                                            children: [
                                              Expanded(
                                                child: buildBtn(
                                                  GameButtonColor.blue,
                                                ),
                                              ),
                                              const SizedBox(width: 14),
                                              Expanded(
                                                child: buildBtn(
                                                  GameButtonColor.green,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(height: 14),
                                        Expanded(
                                          child: Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.stretch,
                                            children: [
                                              Expanded(
                                                child: buildBtn(
                                                  GameButtonColor.yellow,
                                                ),
                                              ),
                                              const SizedBox(width: 14),
                                              Expanded(
                                                child: buildBtn(
                                                  GameButtonColor.red,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (feedback != null)
                          GameFeedbackOverlay(
                            isSuccess: feedback.isSuccess,
                            message: feedback.message,
                            effectId: cubit.selectedEffect,
                          ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SensorBanner extends StatelessWidget {
  final Challenge challenge;
  final bool sensorUnavailable;
  final void Function(GameSensorAction action) onFallbackAction;

  const _SensorBanner({
    required this.challenge,
    required this.sensorUnavailable,
    required this.onFallbackAction,
  });

  @override
  Widget build(BuildContext context) {
    final isShake = challenge.type == ChallengeType.shakePhone;
    final targetAction = isShake
        ? GameSensorAction.shake
        : (challenge.tiltDirection == TiltDirection.left
              ? GameSensorAction.tiltLeft
              : GameSensorAction.tiltRight);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.neonCyan.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.neonCyan.withValues(alpha: 0.45)),
      ),
      child: Row(
        children: [
          Icon(
            isShake ? Icons.vibration_rounded : Icons.screen_rotation_rounded,
            color: AppColors.neonCyan,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              sensorUnavailable
                  ? 'Motion sensor unavailable on this device'
                  : (isShake
                        ? 'Shake device briskly!'
                        : 'Tilt device ${challenge.tiltDirection == TiltDirection.left ? 'left' : 'right'}!'),
              style: AppTextStyle.smallBody.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (sensorUnavailable)
            ElevatedButton(
              onPressed: () => onFallbackAction(targetAction),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.neonCyan,
                foregroundColor: AppColors.black,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                minimumSize: Size.zero,
              ),
              child: Text(
                isShake ? 'Tap to Shake' : 'Tap to Tilt',
                style: AppTextStyle.smallBody.copyWith(
                  color: AppColors.black,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PowerUpBar extends StatelessWidget {
  final GameCubit cubit;
  final bool enabled;

  const _PowerUpBar({required this.cubit, required this.enabled});

  IconData _iconFor(PowerUpType type) {
    switch (type) {
      case PowerUpType.extraTime:
        return Icons.more_time_rounded;
      case PowerUpType.freezeTime:
        return Icons.ac_unit_rounded;
      case PowerUpType.shield:
        return Icons.shield_rounded;
      case PowerUpType.skipChallenge:
        return Icons.skip_next_rounded;
      case PowerUpType.hint:
        return Icons.lightbulb_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: PowerUpType.values.map((type) {
        final count = cubit.powerUpCount(type);
        final isActive = (type == PowerUpType.shield && cubit.hasShield) ||
            (type == PowerUpType.freezeTime && cubit.isTimeFrozen);
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: GestureDetector(
              onTap: enabled ? () => cubit.activatePowerUp(type) : null,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: isActive
                      ? AppColors.neonCyan.withValues(alpha: 0.22)
                      : AppColors.cardSurface.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isActive
                        ? AppColors.neonCyan
                        : Colors.white.withValues(alpha: 0.1),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _iconFor(type),
                      size: 18,
                      color: isActive ? AppColors.neonCyan : AppColors.neonGold,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      count > 0 ? 'x$count' : '${type.cost}c',
                      style: AppTextStyle.smallHint.copyWith(
                        fontSize: 9.5,
                        color: count > 0 ? AppColors.gameGreen : AppColors.textSub,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
