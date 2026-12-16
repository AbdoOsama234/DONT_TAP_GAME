import 'package:dont_tap/core/services/sensor_service.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';

import '../entities/challenge.dart';
import '../entities/game_enums.dart';

class ChallengeProgress extends Equatable {
  final int count;
  final Set<GameButtonColor> tappedColors;
  final int sequenceIndex;

  const ChallengeProgress({
    this.count = 0,
    this.tappedColors = const {},
    this.sequenceIndex = 0,
  });

  ChallengeProgress copyWith({
    int? count,
    Set<GameButtonColor>? tappedColors,
    int? sequenceIndex,
  }) {
    return ChallengeProgress(
      count: count ?? this.count,
      tappedColors: tappedColors ?? this.tappedColors,
      sequenceIndex: sequenceIndex ?? this.sequenceIndex,
    );
  }

  @override
  List<Object?> get props => [count, tappedColors, sequenceIndex];
}

class ValidationResult extends Equatable {
  final RoundOutcome outcome;
  final ChallengeProgress progress;
  final String? feedbackMessage;

  const ValidationResult({
    required this.outcome,
    required this.progress,
    this.feedbackMessage,
  });

  @override
  List<Object?> get props => [outcome, progress, feedbackMessage];
}

class ChallengeValidator {
  const ChallengeValidator();

  ValidationResult validateButtonTap({
    required Challenge challenge,
    required GameButtonColor tappedColor,
    required ChallengeProgress progress,
  }) {
    switch (challenge.type) {
      case ChallengeType.tapSpecific:
      case ChallengeType.tapOpposite:
      case ChallengeType.avoidSpecific:
      case ChallengeType.colorSwap:
      case ChallengeType.noMistake:
      case ChallengeType.distraction:
      case ChallengeType.randomChaos:
        if (challenge.forbiddenColors.contains(tappedColor)) {
          return ValidationResult(
            outcome: RoundOutcome.failure,
            progress: progress,
            feedbackMessage: 'Tapped forbidden ${tappedColor.label}!'.tr(),
          );
        }
        if (challenge.targetColors.contains(tappedColor)) {
          return ValidationResult(
            outcome: RoundOutcome.success,
            progress: progress.copyWith(count: 1),
            feedbackMessage: 'Nice!'.tr(),
          );
        }
        return ValidationResult(
          outcome: RoundOutcome.failure,
          progress: progress,
          feedbackMessage: 'Wrong color!'.tr(),
        );

      case ChallengeType.reversedInstruction:
        if (challenge.forbiddenColors.contains(tappedColor)) {
          return ValidationResult(
            outcome: RoundOutcome.failure,
            progress: progress,
            feedbackMessage: 'Reversed trap!'.tr(),
          );
        }
        if (challenge.targetColors.contains(tappedColor)) {
          return ValidationResult(
            outcome: RoundOutcome.success,
            progress: progress.copyWith(count: 1),
            feedbackMessage: 'Smart!'.tr(),
          );
        }
        return ValidationResult(
          outcome: RoundOutcome.failure,
          progress: progress,
          feedbackMessage: 'Reversed trap!'.tr(),
        );

      case ChallengeType.tapAllExcept:
      case ChallengeType.doubleTrouble:
        if (challenge.forbiddenColors.contains(tappedColor)) {
          return ValidationResult(
            outcome: RoundOutcome.failure,
            progress: progress,
            feedbackMessage: 'Avoid ${tappedColor.label}!'.tr(),
          );
        }
        if (!challenge.targetColors.contains(tappedColor)) {
          return ValidationResult(
            outcome: RoundOutcome.failure,
            progress: progress,
            feedbackMessage: 'Wrong color!'.tr(),
          );
        }
        final updatedSet = Set<GameButtonColor>.from(progress.tappedColors)
          ..add(tappedColor);
        final updatedProgress = progress.copyWith(
          tappedColors: updatedSet,
          count: updatedSet.length,
        );
        if (updatedSet.length >= challenge.requiredCount) {
          return ValidationResult(
            outcome: RoundOutcome.success,
            progress: updatedProgress,
            feedbackMessage: 'All cleared!'.tr(),
          );
        }
        return ValidationResult(
          outcome: RoundOutcome.inProgress,
          progress: updatedProgress,
        );

      case ChallengeType.tapFast:
      case ChallengeType.speedRush:
        if (!challenge.targetColors.contains(tappedColor)) {
          return ValidationResult(
            outcome: RoundOutcome.failure,
            progress: progress,
            feedbackMessage: 'Wrong button!'.tr(),
          );
        }
        final nextCount = progress.count + 1;
        final updatedProgress = progress.copyWith(count: nextCount);
        if (nextCount >= challenge.requiredCount) {
          return ValidationResult(
            outcome: RoundOutcome.success,
            progress: updatedProgress,
            feedbackMessage: 'Lightning fast!'.tr(),
          );
        }
        return ValidationResult(
          outcome: RoundOutcome.inProgress,
          progress: updatedProgress,
        );

      case ChallengeType.memorizeSequence:
        if (progress.sequenceIndex >= challenge.sequence.length) {
          return ValidationResult(
            outcome: RoundOutcome.success,
            progress: progress,
          );
        }
        final expected = challenge.sequence[progress.sequenceIndex];
        if (tappedColor != expected) {
          return ValidationResult(
            outcome: RoundOutcome.failure,
            progress: progress,
            feedbackMessage: 'Wrong sequence!'.tr(),
          );
        }
        final nextIndex = progress.sequenceIndex + 1;
        final updatedProgress = progress.copyWith(
          sequenceIndex: nextIndex,
          count: nextIndex,
        );
        if (nextIndex >= challenge.sequence.length) {
          return ValidationResult(
            outcome: RoundOutcome.success,
            progress: updatedProgress,
            feedbackMessage: 'Perfect memory!'.tr(),
          );
        }
        return ValidationResult(
          outcome: RoundOutcome.inProgress,
          progress: updatedProgress,
        );

      case ChallengeType.dontTouch:
      case ChallengeType.survival:
        return ValidationResult(
          outcome: RoundOutcome.failure,
          progress: progress,
          feedbackMessage: 'You touched it!'.tr(),
        );

      case ChallengeType.shakePhone:
      case ChallengeType.tiltPhone:
        // Sensor challenges ignore accidental button brushes.
        return ValidationResult(
          outcome: RoundOutcome.inProgress,
          progress: progress,
        );
    }
  }

  ValidationResult validateScreenTouch({
    required Challenge challenge,
    required ChallengeProgress progress,
  }) {
    if (challenge.type == ChallengeType.dontTouch ||
        challenge.type == ChallengeType.survival) {
      return ValidationResult(
        outcome: RoundOutcome.failure,
        progress: progress,
        feedbackMessage: 'You touched the screen!'.tr(),
      );
    }
    return ValidationResult(
      outcome: RoundOutcome.inProgress,
      progress: progress,
    );
  }

  ValidationResult validateSensorAction({
    required Challenge challenge,
    required GameSensorAction action,
    required ChallengeProgress progress,
  }) {
    if (challenge.type == ChallengeType.shakePhone &&
        action == GameSensorAction.shake) {
      return ValidationResult(
        outcome: RoundOutcome.success,
        progress: progress.copyWith(count: 1),
        feedbackMessage: 'Shaken!'.tr(),
      );
    }

    if (challenge.type == ChallengeType.tiltPhone) {
      final expected = challenge.tiltDirection == TiltDirection.left
          ? GameSensorAction.tiltLeft
          : GameSensorAction.tiltRight;
      if (action == expected) {
        return ValidationResult(
          outcome: RoundOutcome.success,
          progress: progress.copyWith(count: 1),
          feedbackMessage: 'Nice tilt!'.tr(),
        );
      }
    }

    return ValidationResult(
      outcome: RoundOutcome.inProgress,
      progress: progress,
    );
  }

  ValidationResult validateTimeout({
    required Challenge challenge,
    required ChallengeProgress progress,
  }) {
    if (challenge.succeedsOnTimeout) {
      return ValidationResult(
        outcome: RoundOutcome.success,
        progress: progress,
        feedbackMessage: 'Self control!'.tr(),
      );
    }
    return ValidationResult(
      outcome: RoundOutcome.failure,
      progress: progress,
      feedbackMessage: "Time's up!".tr(),
    );
  }
}
