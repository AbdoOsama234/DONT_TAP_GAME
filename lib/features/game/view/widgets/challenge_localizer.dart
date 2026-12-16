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
      case ChallengeType.colorSwap:
        final color = challenge.targetColors.first.label.tr();
        return 'اضغط $color!';
      case ChallengeType.doubleTrouble:
        final colors =
            challenge.targetColors.map((e) => e.label.tr()).toList();
        return 'اضغط ${colors.join(' و ')}!';
      case ChallengeType.noMistake:
        final color = challenge.targetColors.first.label.tr();
        return 'دقة عالية: اضغط $color!';
      case ChallengeType.speedRush:
        final color = challenge.targetColors.first.label.tr();
        return 'أسرع! اضغط $color ${challenge.requiredCount} مرات!';
      case ChallengeType.survival:
        return 'اصمد! لا تلمس الشاشة!';
      case ChallengeType.distraction:
        final target = challenge.targetColors.first.label.tr();
        return 'تجاهل التشتيت واضغط $target!';
      case ChallengeType.randomChaos:
        final target = challenge.targetColors.first.label.tr();
        return 'فوضى: اضغط $target!';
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
      case ChallengeType.colorSwap:
        final color = challenge.targetColors.first.label.tr();
        return 'تبديل الألوان! ابحث عن $color';
      case ChallengeType.doubleTrouble:
        return 'اضغط اللونين المطلوبين قبل انتهاء الوقت';
      case ChallengeType.noMistake:
        return 'ممنوع الخطأ — وقت ضيق جداً!';
      case ChallengeType.speedRush:
        return 'اضغط بأقصى سرعة ممكنة!';
      case ChallengeType.survival:
        return 'لا تلمس أي شيء حتى ينتهي المؤقت';
      case ChallengeType.distraction:
        return 'لا تنخدع باللون المشتت!';
      case ChallengeType.randomChaos:
        return 'ترتيب متبدل ولون خادع!';
    }
  }
}
