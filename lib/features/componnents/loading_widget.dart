import 'package:flutter/material.dart';
import 'package:dont_tap/core/app_colors.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

class LoaderWidget extends StatelessWidget {
  const LoaderWidget({
    super.key,
    this.size = 46,
    this.color = AppColors.neonCyan,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return LoadingAnimationWidget.threeArchedCircle(size: size, color: color);
  }
}
