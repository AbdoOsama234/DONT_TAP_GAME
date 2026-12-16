import 'package:dont_tap/features/game/domain/entities/challenge.dart';
import 'package:dont_tap/features/game/domain/entities/game_enums.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class ChallengeLocalizer {
  static bool _isArabic(BuildContext context) {
    return (EasyLocalization.of(context)?.locale.languageCode ?? 'en') == 'ar';
  }

  static String instruction(BuildContext context, Challenge challenge) {
    if (!_isArabic(context)) return challenge.instruction;

    switch (challenge.type) {
      case ChallengeType.tapSpecific:
        final color = challenge.targetColors.first.label.tr();
        return 'اضغط زر $color!';
      case ChallengeType.avoidSpecific:
        final color = challenge.forbiddenColors.first.label.tr();
        return 'لا تضغط $color!';
      case ChallengeType.tapAllExcept:
        final color = challenge.forbiddenColors.first.label.tr();
        return 'اضغط كل الأزرار ما عدا $color!';
      case ChallengeType.dontTouch:
        return 'لا تلمس أي شيء!';
      case ChallengeType.tapOpposite:
        final baseColor = challenge.targetColors.first.opposite.label.tr();
        return 'اضغط عكس اللون $baseColor!';
      case ChallengeType.tapFast:
        final color = challenge.targetColors.first.label.tr();
        return 'اضغط $color ${challenge.requiredCount} مرات!';
      case ChallengeType.memorizeSequence:
        return 'أعد نفس التسلسل!';
      case ChallengeType.shakePhone:
        return 'هزّ هاتفك!';
      case ChallengeType.tiltPhone:
        final dir = challenge.tiltDirection == TiltDirection.left
            ? 'لليسار'
            : 'لليمين';
        return 'أمِل الهاتف $dir!';
      case ChallengeType.reversedInstruction:
        if (challenge.instruction.startsWith("DON'T")) {
          final color = challenge.targetColors.first.label.tr();
          return 'لا تضغط $color!';
        } else {
          final color = challenge.forbiddenColors.first.label.tr();
          return 'اضغط $color!';
        }
    }
  }

  static String? subtitle(BuildContext context, Challenge challenge) {
    if (challenge.subtitle == null) return null;
    if (!_isArabic(context)) return challenge.subtitle;

    switch (challenge.type) {
      case ChallengeType.tapSpecific:
        return 'اقرأ الكلمة، وليس لون الحبر!';
      case ChallengeType.avoidSpecific:
        return 'اضغط أي لون آخر';
      case ChallengeType.tapAllExcept:
        return 'اضغط الأزرار الـ ٣ الآمنة';
      case ChallengeType.dontTouch:
        return 'أبعد يديك حتى ينتهي الوقت';
      case ChallengeType.tapOpposite:
        return 'أزرق ↔ أصفر  •  أخضر ↔ أحمر';
      case ChallengeType.tapFast:
        return 'اضغط بأسرع ما يمكن!';
      case ChallengeType.memorizeSequence:
        return 'راقب جيداً ثم اضغط ${challenge.requiredCount} ألوان بالترتيب';
      case ChallengeType.shakePhone:
        return 'هزّ الهاتف بسرعة قبل انتهاء الوقت';
      case ChallengeType.tiltPhone:
        final dir = challenge.tiltDirection == TiltDirection.left
            ? 'اليسار'
            : 'اليمين';
        return 'أمِل جهازك نحو $dir';
      case ChallengeType.reversedInstruction:
        if (challenge.instruction.startsWith("DON'T")) {
          final color = challenge.targetColors.first.label.tr();
          return 'معكوس! افعل العكس — اضغط $color';
        }
        return 'معكوس! افعل العكس — اضغط لوناً آخر';
    }
  }
}
