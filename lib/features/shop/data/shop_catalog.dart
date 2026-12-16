import 'package:dont_tap/core/app_colors.dart';
import 'package:dont_tap/features/game/domain/entities/economy_config.dart';
import 'package:flutter/material.dart';
import 'models/shop_item_model.dart';

class ShopCatalog {
  static const List<ShopItemModel> powerUps = [
    ShopItemModel(
      id: 'extraTime',
      name: 'Extra Time',
      description: 'Adds 2 seconds to the current round.',
      price: EconomyConfig.extraTimeCost,
      category: ShopCategory.powerUp,
      previewPrimary: AppColors.neonCyan,
      previewSecondary: AppColors.gameBlue,
      icon: Icons.more_time_rounded,
    ),
    ShopItemModel(
      id: 'freezeTime',
      name: 'Freeze Time',
      description: 'Freezes the countdown for 2 seconds.',
      price: EconomyConfig.freezeTimeCost,
      category: ShopCategory.powerUp,
      previewPrimary: AppColors.gameBlue,
      previewSecondary: AppColors.purpleAccent,
      icon: Icons.ac_unit_rounded,
    ),
    ShopItemModel(
      id: 'shield',
      name: 'Shield',
      description: 'Protects you from one incorrect action.',
      price: EconomyConfig.shieldCost,
      category: ShopCategory.powerUp,
      previewPrimary: AppColors.gameGreen,
      previewSecondary: AppColors.neonCyan,
      icon: Icons.shield_rounded,
    ),
    ShopItemModel(
      id: 'skipChallenge',
      name: 'Skip Challenge',
      description: 'Replaces the current challenge with a new one.',
      price: EconomyConfig.skipChallengeCost,
      category: ShopCategory.powerUp,
      previewPrimary: AppColors.orange,
      previewSecondary: AppColors.gameRed,
      icon: Icons.skip_next_rounded,
    ),
    ShopItemModel(
      id: 'hint',
      name: 'Hint',
      description: 'Shows a helpful hint without auto-completing.',
      price: EconomyConfig.hintCost,
      category: ShopCategory.powerUp,
      previewPrimary: AppColors.neonGold,
      previewSecondary: AppColors.orange,
      icon: Icons.lightbulb_rounded,
    ),
  ];
  static const List<ShopItemModel> skins = [
    ShopItemModel(
      id: 'classic',
      name: 'Classic Arcade',
      description: 'Crisp 3D arcade push-buttons.',
      price: 0,
      category: ShopCategory.skin,
      previewPrimary: AppColors.gameBlue,
      previewSecondary: AppColors.gameRed,
      icon: Icons.gamepad_rounded,
    ),
    ShopItemModel(
      id: 'neon_pulse',
      name: 'Neon Pulse',
      description: 'Electric outer glow & bright rim.',
      price: 100,
      category: ShopCategory.skin,
      previewPrimary: AppColors.neonCyan,
      previewSecondary: AppColors.neonPink,
      icon: Icons.bolt_rounded,
    ),
    ShopItemModel(
      id: 'cyber_glass',
      name: 'Cyber Glass',
      description: 'Translucent frosted glass tiles.',
      price: 200,
      category: ShopCategory.skin,
      previewPrimary: AppColors.purpleAccent,
      previewSecondary: AppColors.neonCyan,
      icon: Icons.blur_on_rounded,
    ),
    ShopItemModel(
      id: 'pixel_retro',
      name: 'Retro 8-Bit',
      description: 'Sharp blocky retro arcade pads.',
      price: 300,
      category: ShopCategory.skin,
      previewPrimary: AppColors.gameGreen,
      previewSecondary: AppColors.gameYellow,
      icon: Icons.grid_view_rounded,
    ),
    ShopItemModel(
      id: 'royal_gold',
      name: 'Royal Gold',
      description: 'Championship metallic gold trim.',
      price: 500,
      category: ShopCategory.skin,
      previewPrimary: AppColors.neonGold,
      previewSecondary: AppColors.orange,
      icon: Icons.workspace_premium_rounded,
    ),
  ];

  static const List<ShopItemModel> themes = [
    ShopItemModel(
      id: 'dark_purple',
      name: 'Dark Void',
      description: 'Signature deep purple neon arena.',
      price: 0,
      category: ShopCategory.theme,
      previewPrimary: Color(0xFF1A1533),
      previewSecondary: Color(0xFF131222),
      icon: Icons.nights_stay_rounded,
    ),
    ShopItemModel(
      id: 'synth_night',
      name: 'Synthwave Night',
      description: 'Vibrant magenta & indigo night.',
      price: 150,
      category: ShopCategory.theme,
      previewPrimary: Color(0xFF281140),
      previewSecondary: Color(0xFF140926),
      icon: Icons.auto_awesome_rounded,
    ),
    ShopItemModel(
      id: 'cyber_matrix',
      name: 'Cyber Matrix',
      description: 'Deep teal-slate hacker grid.',
      price: 250,
      category: ShopCategory.theme,
      previewPrimary: Color(0xFF0E2933),
      previewSecondary: Color(0xFF0A161F),
      icon: Icons.memory_rounded,
    ),
    ShopItemModel(
      id: 'crimson_rush',
      name: 'Crimson Arena',
      description: 'High-stakes dark ruby backdrop.',
      price: 350,
      category: ShopCategory.theme,
      previewPrimary: Color(0xFF331122),
      previewSecondary: Color(0xFF190A13),
      icon: Icons.local_fire_department_rounded,
    ),
  ];

  static const List<ShopItemModel> effects = [
    ShopItemModel(
      id: 'none',
      name: 'Clean Flash',
      description: 'Standard crisp round feedback.',
      price: 0,
      category: ShopCategory.effect,
      previewPrimary: AppColors.white,
      previewSecondary: AppColors.purpleAccent,
      icon: Icons.flash_on_rounded,
    ),
    ShopItemModel(
      id: 'neon_ring',
      name: 'Neon Ring',
      description: 'Expanding cyan halo on every win.',
      price: 120,
      category: ShopCategory.effect,
      previewPrimary: AppColors.neonCyan,
      previewSecondary: AppColors.purpleAccent,
      icon: Icons.radio_button_checked_rounded,
    ),
    ShopItemModel(
      id: 'star_pop',
      name: 'Star Pop',
      description: 'Radiant golden star burst effect.',
      price: 220,
      category: ShopCategory.effect,
      previewPrimary: AppColors.neonGold,
      previewSecondary: AppColors.neonPink,
      icon: Icons.star_rounded,
    ),
    ShopItemModel(
      id: 'shockwave',
      name: 'Shockwave',
      description: 'Full-screen electric pulse wave.',
      price: 350,
      category: ShopCategory.effect,
      previewPrimary: AppColors.neonPink,
      previewSecondary: AppColors.neonCyan,
      icon: Icons.waves_rounded,
    ),
  ];

  static LinearGradient gradientForTheme(String themeId) {
    final theme = themes.firstWhere(
      (t) => t.id == themeId,
      orElse: () => themes.first,
    );
    return LinearGradient(
      colors: [
        theme.previewPrimary,
        theme.previewSecondary,
        const Color(0xFF0D0C18),
      ],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    );
  }
}
