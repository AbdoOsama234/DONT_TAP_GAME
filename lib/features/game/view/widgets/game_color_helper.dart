import 'package:dont_tap/core/app_colors.dart';
import 'package:dont_tap/features/game/domain/entities/game_enums.dart';
import 'package:flutter/material.dart';

extension GameButtonColorUi on GameButtonColor {
  Color get primaryColor {
    switch (this) {
      case GameButtonColor.blue:
        return AppColors.gameBlue;
      case GameButtonColor.green:
        return AppColors.gameGreen;
      case GameButtonColor.yellow:
        return AppColors.gameYellow;
      case GameButtonColor.red:
        return AppColors.gameRed;
    }
  }

  Color get darkShade {
    switch (this) {
      case GameButtonColor.blue:
        return AppColors.gameBlueDark;
      case GameButtonColor.green:
        return AppColors.gameGreenDark;
      case GameButtonColor.yellow:
        return AppColors.gameYellowDark;
      case GameButtonColor.red:
        return AppColors.gameRedDark;
    }
  }

  Color get textColor {
    switch (this) {
      case GameButtonColor.yellow:
        return const Color(0xFF1A1533);
      case GameButtonColor.blue:
      case GameButtonColor.green:
      case GameButtonColor.red:
        return Colors.white;
    }
  }

  IconData get iconData {
    switch (this) {
      case GameButtonColor.blue:
        return Icons.water_drop_rounded;
      case GameButtonColor.green:
        return Icons.eco_rounded;
      case GameButtonColor.yellow:
        return Icons.bolt_rounded;
      case GameButtonColor.red:
        return Icons.local_fire_department_rounded;
    }
  }
}
