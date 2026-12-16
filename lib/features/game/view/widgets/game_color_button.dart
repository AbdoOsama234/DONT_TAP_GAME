import 'package:dont_tap/core/app_colors.dart';
import 'package:dont_tap/core/text_style.dart';
import 'package:dont_tap/features/game/domain/entities/game_enums.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'game_color_helper.dart';

class GameColorButton extends StatefulWidget {
  final GameButtonColor buttonColor;
  final String skinId;
  final VoidCallback onTap;
  final bool isHighlighted;
  final bool isDimmed;
  final bool isCompleted;
  final bool enabled;

  const GameColorButton({
    super.key,
    required this.buttonColor,
    required this.skinId,
    required this.onTap,
    this.isHighlighted = false,
    this.isDimmed = false,
    this.isCompleted = false,
    this.enabled = true,
  });

  @override
  State<GameColorButton> createState() => _GameColorButtonState();
}

class _GameColorButtonState extends State<GameColorButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final base = widget.buttonColor.primaryColor;
    final dark = widget.buttonColor.darkShade;
    final isRetro = widget.skinId == 'pixel_retro';
    final isNeon = widget.skinId == 'neon_pulse';
    final isCyber = widget.skinId == 'cyber_glass';
    final isGold = widget.skinId == 'royal_gold';

    final radius = isRetro ? 8.0 : 24.0;

    BorderSide borderSide = BorderSide(
      color: widget.isHighlighted
          ? Colors.white
          : Colors.white.withValues(alpha: 0.22),
      width: widget.isHighlighted ? 3.5 : 1.5,
    );

    if (isNeon) {
      borderSide = BorderSide(
        color: widget.isHighlighted
            ? Colors.white
            : base.withValues(alpha: 0.95),
        width: widget.isHighlighted ? 4 : 2.5,
      );
    } else if (isGold) {
      borderSide = const BorderSide(color: AppColors.neonGold, width: 2.5);
    }

    final decoration = BoxDecoration(
      borderRadius: BorderRadius.circular(radius),
      gradient: isCyber
          ? LinearGradient(
              colors: [
                base.withValues(alpha: 0.78),
                dark.withValues(alpha: 0.92),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            )
          : LinearGradient(
              colors: [base, dark],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
      border: Border.fromBorderSide(borderSide),
      boxShadow: [
        if (!isRetro)
          BoxShadow(
            color: (widget.isHighlighted || isNeon)
                ? base.withValues(alpha: 0.72)
                : dark.withValues(alpha: 0.65),
            blurRadius: widget.isHighlighted ? 26 : (isNeon ? 18 : 10),
            spreadRadius: widget.isHighlighted ? 3 : 0,
            offset: Offset(0, _isPressed ? 2 : 7),
          ),
        if (isRetro)
          BoxShadow(
            color: dark,
            blurRadius: 0,
            offset: Offset(0, _isPressed ? 2 : 8),
          ),
      ],
    );

    return GestureDetector(
      onTapDown: widget.enabled
          ? (_) => setState(() => _isPressed = true)
          : null,
      onTapUp: widget.enabled
          ? (_) {
              setState(() => _isPressed = false);
              widget.onTap();
            }
          : null,
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedScale(
        scale: widget.isHighlighted ? 1.06 : (_isPressed ? 0.94 : 1.0),
        duration: const Duration(milliseconds: 90),
        curve: Curves.easeOut,
        child: AnimatedOpacity(
          opacity: widget.isDimmed ? 0.35 : 1.0,
          duration: const Duration(milliseconds: 150),
          child: Container(
            decoration: decoration,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Glossy top highlight
                Positioned(
                  top: 8,
                  left: 16,
                  right: 16,
                  child: Container(
                    height: 10,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(radius),
                      color: Colors.white.withValues(
                        alpha: isRetro ? 0.12 : 0.22,
                      ),
                    ),
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      widget.isCompleted
                          ? Icons.check_circle_rounded
                          : widget.buttonColor.iconData,
                      size: 38,
                      color: widget.buttonColor.textColor,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      widget.buttonColor.label.tr(),
                      style: AppTextStyle.smallHeadline.copyWith(
                        color: widget.buttonColor.textColor,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
