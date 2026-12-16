import 'package:flutter/material.dart';

class AppColors {
  // Primary dark purple game backgrounds
  static const Color backGround = Color(0xFF131222);
  static const Color backGround2 = Color(0xFF1B1A28);
  static const Color cardSurface = Color(0xFF25233A);
  static const Color cardSurfaceLight = Color(0xFF2F2C4A);

  // Text colors
  static const Color textMain = Colors.white;
  static const Color textSub = Color(0xFFB3B3C6);

  // Brand / Neon accents
  static const Color primaryLight = Color(0xFFFF5E7E);
  static const Color primaryDark = Color(0xFFB31237);
  static const Color primary = Color(0xFFE50046);
  static const Color purpleAccent = Color(0xFF8B5CF6);
  static const Color purpleDark = Color(0xFF5B21B6);
  static const Color neonCyan = Color(0xFF00E5FF);
  static const Color neonPink = Color(0xFFFF2E93);
  static const Color neonGold = Color(0xFFFFD54F);

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primaryLight, primaryDark],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient purpleGradient = LinearGradient(
    colors: [Color(0xFF7C3AED), Color(0xFF4C1D95)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient backgroundGradient = LinearGradient(
    colors: [Color(0xFF1A1533), Color(0xFF131222), Color(0xFF0D0C18)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // Four core game button colors (light + dark 3D shades)
  static const Color gameBlue = Color(0xFF1E90FF);
  static const Color gameBlueDark = Color(0xFF0E53A7);

  static const Color gameGreen = Color(0xFF18C964);
  static const Color gameGreenDark = Color(0xFF0A7D3B);

  static const Color gameYellow = Color(0xFFFFD426);
  static const Color gameYellowDark = Color(0xFFB58900);

  static const Color gameRed = Color(0xFFFF3355);
  static const Color gameRedDark = Color(0xFFA80D2B);

  // Utility colors
  static Color borderColor = Colors.white.withValues(alpha: .08);
  static Color shadowColor = Colors.black.withValues(alpha: .4);
  static Color iconBorderColor = Colors.white.withValues(alpha: 0.12);
  static const Color darkGrey = Color(0xff6E6A7C);
  static const Color lightgrey = Color(0xffa5a5a5);
  static const Color grey = Color(0xff7F7F7F);
  static const Color black = Color(0xff000000);
  static const Color white = Color(0xffFFFFFF);
  static const Color yellow = gameYellow;
  static const Color green = gameGreen;
  static const Color deepPurple = Colors.deepPurple;
  static const Color red = gameRed;
  static const Color hintText = Color(0xffBABABA);
  static const Color orange = Color(0xffFF7D53);
  static const Color blue = gameBlue;
  static const Color error = gameRed;
}
